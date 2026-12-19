# MAILBOX

## Mailbox: An Inter-CPU Mailbox

The *Mailbox* is a bi-directional, inter-CPU mailbox for delivering messages between CPUs without requiring shared memory.

A single message consists of a packet up to 1024 words long, where each word is 32 bits in length.

Both CPUs are considered as “peers”; each can initiate a packet at-will.

The bus signal layout is as follows:

```text
layout = [
  # data going to the peer. `valid` indicates data is ready to be written;
  # `ready` acknowledges the current write
  ("w_dat", 32, DIR_M_TO_S),
  ("w_valid", 1, DIR_M_TO_S),
  ("w_ready", 1, DIR_S_TO_M),
  # Interrupt signal to peer.
  # A single pulse used to indicate when the full packet is in the FIFO.
  ("w_done", 1, DIR_M_TO_S),
  # data coming from the peer
  ("r_dat", 32, DIR_S_TO_M),
  ("r_valid", 1, DIR_S_TO_M),
  ("r_ready", 1, DIR_M_TO_S),
  # Interrupt signal from peer.
  # A single pulse used to indicate when the full packet is in the FIFO.
  ("r_done", 1, DIR_S_TO_M),
  # Bi-directional sync signal. This can be used at any time to recover the protocol
  # to a known state.
  # The signal is cross-wired, e.g. `w_abort` on one peer connects to `r_abort` on
  # the other. Either peer can assert `w_abort`, and it must stay asserted until
  # `r_abort` is pulsed to acknowledge the abort.
  # Asserting `w_abort` immediately clears the sender's FIFO, and blocks new data
  # from being loaded until `r_abort` is asserted.
  # In the case that both happen to simultaneously assert `w_abort`,
  # the protocol completes in one cycle.
  ("w_abort", 1, DIR_M_TO_S),
  ("r_abort", 1, DIR_S_TO_M),
]
```

## Data Transfer Protocol

The protocol has two levels, one at a MAC level, and one at an APP level.

The MAC level protocol controls synchronization of data transfer, and the transfer of single, fully-formed packets between the devices. The MAC protocol is implemented by this hardware block.

The APP protocol is managed by the operating system, and can be considered advisory as just one of many ways to use this system to communicate between CPUs. However, it helps to ground the protocol in an APP framework as some details of the MAC impact the APP framework, especially around synchronization and conflict avoidance.

Each peer has a channel to write data to the other peer, using 32 bits *dat*, one *valid* to indicate when data is available, and *ready* to indicate when the data has been latched by the corresponding peer’s hardware FIFO. Generally, *valid*/*ready* is managed exclusively by hardware state machines and the host CPUs are not aware of these signals; they mainly exist to avoid overflowing the FIFO in the case that one is pipelining multiple packets through the interface.

There is an additional *done* signal which is asserted for exactly one cycle, and it indicates to the other peer that the sender has finished writing all the data for a given packet. The *done* signal is provided so that the corresponding peer does not need to busy-monitor the FIFO depth.

![Mailbox data transfer protocol diagram](images/mailbox-data-transfer-protocol.png)

The above example shows a packet with a length of four words being transmitted. The first word takes an extra cycle to be acknowledged; the remaining three are immediately accepted. The *done* signal could come as early as simultaneously with the last *ready*, but in practice it comes a couple cycles later since it would be triggered by a write from the CPU to the *done* register.

The data transfer protocol is symmetric across the peers.

## Abort Protocol

The abort protocol is used to recover the protocol to a known state: all FIFOs empty, and both hosts' state machines in an idle state. This is accomplished by cross-wiring *w_abort* on the sending peer to *r_abort* on the corresponding peer. Either peer can assert *w_abort*, and it must stay asserted until *r_abort* is pulsed to acknowledge the abort condition. At the conclusion of the protocol, both FIFOs are empty and their protocol state machines are idle.

![Mailbox abort protocol diagram](images/mailbox-abort-protocol-1.png)

In the diagram above, the initiating peer is the *w\_* signal set, and the corresponding peer is the *r\_* signal set. Here, the *w\_* CPU issues a write operation by writing *1* to the *control* CSR’s *abort* bit. This results in *w_abort* being asserted and held, while simultaneously both the receive and send FIFOs being cleared and refusing to accept any further data. The assertion of *w_abort* is received by the corresponding peer, which triggers an interrupt (rendered as a single pulse *r_abort_int*; but the *pending* bit is sticky until cleared).

The link stays in this state until the receiver’s main loop or IRQ handler runs and acknowledges the abort condition by writing to its *control* CSR *abort* bit. Note that the IRQ handler has to be written such that any in-progress operation is truly aborted. Thus, a peer’s FIFO interaction code should probably be written as follows:

- Main loop decides it needs to interact with the FIFO
- Disable abort response IRQ
- Interact with the FIFO
- Re-enable abort response IRQ; at which point an IRQ would fire triggering the abort response
- Inside the abort response IRQ, side-effect any state machine variables back to an initial state
- Resume main loop code, which should now check & handle any residual clean-up from an abort

At this point, both sides drop their *abort* signals, both state machines return to an *IDLE* state, and all FIFOs are empty. An *abort_done* interrupt is triggered for the initiator (one is not necessary for the responder, because it already has to acknowledge to the abort by asserting abort in response), but it may be masked and polled if the initiating CPU prefers to monitor the abort by polling.

In order to make the case work where both peers attempt to initiate an abort at the same time, the initiator guarantees that on asserting *w_abort* it is immediately ready to act on an *r_abort* pulse. This means the hardware guarantees two things:

- All FIFOs are cleared by the request
- The incoming *abort* response line is prevented from generating an interrupt

![Mailbox abort protocol diagram (cycle-accurate variant)](images/mailbox-abort-protocol-2.png)

Above is the rare edge case of a cycle-perfect simultaneous abort request. It “just works”, and both devices immediately transition from *REQ* -\> *IDLE*, without either going through *ACK*.

![Mailbox abort protocol diagram (peer race variant)](images/mailbox-abort-protocol-3.png)

Above is the more common edge case where one peer has initiated an abort, and the other is preparing to initiate at the same time, but is perhaps a cycle or two later. In this case, the late peer would have an interrupt initiated simultaneously with an abort initiation, which would result in the *HANDLER* code running, in this case, the **abort initiator** handler code (not the **abort done** handler).

A naive implementation would re-issue the *abort* bit, triggering the first peer to respond, and the two could ping-pong back and forth in an infinite cycle.

In order to break the cycle, an additional “abort acknowledged” (*abort_ack*) signal is provided, which is set in the case that the respective peer is responding to a request (thus, it would be set for both peers in the above case of the “perfectly aligned” abort request; but more typically it is cleared by the first initiator, and set for the later initiator). The abort handler thus shall always check the *abort_ack* signal, and in the case that it is set, it will not re-acknowledge a previously acknowledged abort, and avoiding an abort storm.

## Application Protocol

The application protocol wraps a packet format around each packet. The general format of a packet is as follows:

- Word 0
  - Bit 31 - set if a response; cleared if initiating
  - Bit 30:16 - sequence number
  - Bit 15:10 - tag
  - Bit 9:0 - length in words of the packet, excluding word 0

The sequence number allows responses to occur out of order with respect to requests.

The tag encodes the operation intended by the packet. Within the tag, further meaning may be ascribed to later fields in the packet. As an example, a *tag* of 0 could indicate an RPC, and in this case *word 1* would encode the desired system call, and then the subsequent words would encode arguments to that system call. After processing the data, the response to this system call would be returned to the corresponding peer, using the same *tag* and *sequence number*, but with the *response* bit set.

Further definition of the protocol would extend from here, for example, a *send* of data could use a tag of *1*, and the response would be with the same tag and sequence number to acknowledge that the sent data was accepted, with the length field specifying the number of words that were accepted.

## Register Listing for MAILBOX

| **Register** | **Address** |
|----|----|
| [MAILBOX_WDATA](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-wdata) | [0xe0018000](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-wdata) |
| [MAILBOX_RDATA](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-rdata) | [0xe0018004](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-rdata) |
| [MAILBOX_EV_STATUS](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-ev-status) | [0xe0018008](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-ev-status) |
| [MAILBOX_EV_PENDING](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-ev-pending) | [0xe001800c](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-ev-pending) |
| [MAILBOX_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-ev-enable) | [0xe0018010](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-ev-enable) |
| [MAILBOX_STATUS](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-status) | [0xe0018014](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-status) |
| [MAILBOX_CONTROL](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-control) | [0xe0018018](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-control) |
| [MAILBOX_DONE](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-done) | [0xe001801c](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-done) |
| [MAILBOX_LOOPBACK](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-loopback) | [0xe0018020](https://ci.betrusted.io/cramium-cpu/mailbox.html#mailbox-loopback) |

### MAILBOX_WDATA

*Address: 0xe0018000 + 0x0 = 0xe0018000*

Write data to outgoing FIFO.

<img src="images/mailbox-image-01-mailbox-wdata.png" alt="MAILBOX_WDATA register layout" class="register-layout">

### MAILBOX_RDATA

*Address: 0xe0018000 + 0x4 = 0xe0018004*

Read data from incoming FIFO.

<img src="images/mailbox-image-02-mailbox-rdata.png" alt="MAILBOX_RDATA register layout" class="register-layout">

### MAILBOX_EV_STATUS

*Address: 0xe0018000 + 0x8 = 0xe0018008*

Triggers if either *tx_err* or *rx_err* are asserted

<img src="images/mailbox-image-03-mailbox-ev-status.png" alt="MAILBOX_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**   | **Description**               |
|-----------|------------|-------------------------------|
| \[0\]     | AVAILABLE  | Level of the available event  |
| \[1\]     | ABORT_INIT | Level of the abort_init event |
| \[2\]     | ABORT_DONE | Level of the abort_done event |
| \[3\]     | ERROR      | Level of the error event      |

### MAILBOX_EV_PENDING

*Address: 0xe0018000 + 0xc = 0xe001800c*

Triggers if either *tx_err* or *rx_err* are asserted

<img src="images/mailbox-image-04-mailbox-ev-pending.png" alt="MAILBOX_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | AVAILABLE | Triggers when the *done* signal was asserted by the corresponding peer |
| \[1\] | ABORT_INIT | Triggers when abort is asserted by the peer, and there is currently no abort in progress |
| \[2\] | ABORT_DONE | Triggers when a previously initiated abort is acknowledged by peer |
| \[3\] | ERROR | Triggers if either *tx_err* or *rx_err* are asserted |

### MAILBOX_EV_ENABLE

*Address: 0xe0018000 + 0x10 = 0xe0018010*

Triggers if either *tx_err* or *rx_err* are asserted

<img src="images/mailbox-image-05-mailbox-ev-enable.png" alt="MAILBOX_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**   | **Description**                          |
|-----------|------------|------------------------------------------|
| \[0\]     | AVAILABLE  | Write a 1 to enable the available Event  |
| \[1\]     | ABORT_INIT | Write a 1 to enable the abort_init Event |
| \[2\]     | ABORT_DONE | Write a 1 to enable the abort_done Event |
| \[3\]     | ERROR      | Write a 1 to enable the error Event      |

### MAILBOX_STATUS

*Address: 0xe0018000 + 0x14 = 0xe0018014*

<img src="images/mailbox-image-06-mailbox-status.png" alt="MAILBOX_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[10:0\] | RX_WORDS | Number of words available to read |
| \[21:11\] | TX_WORDS | Number of words pending in write FIFO. Free space is 1024 - *tx_avail* |
| \[22\] | ABORT_IN_PROGRESS | This bit is set if an *aborting* event was initiated and is still in progress. |
| \[23\] | ABORT_ACK | This bit is set by the peer that acknowledged the incoming abort (the later of the two, in case of an imperfect race condition). The abort response handler should check this bit; if it is set, no new acknowledgement shall be issued. The bit is cleared when an initiator initiates a new abort. The initiator shall also ignore the state of this bit if it is intending to initiate a new abort cycle. |
| \[24\] | TX_ERR | Set if the write FIFO overflowed because we wrote too much data. Cleared on register read. |
| \[25\] | RX_ERR | Set if read FIFO underflowed because we read too much data. Cleared on register read. |

### MAILBOX_CONTROL

*Address: 0xe0018000 + 0x18 = 0xe0018018*

<img src="images/mailbox-image-07-mailbox-control.png" alt="MAILBOX_CONTROL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | ABORT | Write *1* to this field to both initiate and acknowledge an abort. Empties both FIFOs, asserts *aborting*, and prevents an interrupt from being generated by an incoming abort request. New reads & writes are ignored until *aborted* is asserted from the peer.<br>Writing a 1 to this bit triggers the function. |

### MAILBOX_DONE

*Address: 0xe0018000 + 0x1c = 0xe001801c*

<img src="images/mailbox-image-08-mailbox-done.png" alt="MAILBOX_DONE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | DONE | Writing a *1* to this field indicates to the corresponding peer that a full packet is done loading. There is no need to clear this register after writing.<br>Writing a 1 to this bit triggers the function. |

### MAILBOX_LOOPBACK

*Address: 0xe0018000 + 0x20 = 0xe0018020*

<img src="images/mailbox-image-09-mailbox-loopback.png" alt="MAILBOX_LOOPBACK register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | LOOPBACK | Writing a *1* to this field indicates that the mailbox should loopback to the local client. *0* connects it to the external core. |
