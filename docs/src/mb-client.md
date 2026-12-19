# MB_CLIENT

## Thin Mailbox Client

This is a “minimal” mailbox client which has no FIFO of its own. It relies entirely on the other side’s FIFO for the protocol to be efficient.

## Register Listing for MB_CLIENT

| **Register** | **Address** |
|----|----|
| [MB_CLIENT_WDATA](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-wdata) | [0xe0019000](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-wdata) |
| [MB_CLIENT_RDATA](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-rdata) | [0xe0019004](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-rdata) |
| [MB_CLIENT_STATUS](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-status) | [0xe0019008](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-status) |
| [MB_CLIENT_EV_STATUS](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-ev-status) | [0xe001900c](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-ev-status) |
| [MB_CLIENT_EV_PENDING](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-ev-pending) | [0xe0019010](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-ev-pending) |
| [MB_CLIENT_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-ev-enable) | [0xe0019014](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-ev-enable) |
| [MB_CLIENT_CONTROL](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-control) | [0xe0019018](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-control) |
| [MB_CLIENT_DONE](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-done) | [0xe001901c](https://ci.betrusted.io/cramium-cpu/mb_client.html#mb-client-done) |

### MB_CLIENT_WDATA

*Address: 0xe0019000 + 0x0 = 0xe0019000*

Write data to outgoing FIFO.

<img src="images/mb-client-image-01-mb-client-wdata.png" alt="MB_CLIENT_WDATA register layout" class="register-layout">

### MB_CLIENT_RDATA

*Address: 0xe0019000 + 0x4 = 0xe0019004*

Read data from incoming FIFO.

<img src="images/mb-client-image-02-mb-client-rdata.png" alt="MB_CLIENT_RDATA register layout" class="register-layout">

### MB_CLIENT_STATUS

*Address: 0xe0019000 + 0x8 = 0xe0019008*

<img src="images/mb-client-image-03-mb-client-status.png" alt="MB_CLIENT_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | RX_AVAIL | Rx data is available |
| \[1\] | TX_FREE | Tx register can be written |
| \[2\] | ABORT_IN_PROGRESS | This bit is set if an *aborting* event was initiated and is still in progress. |
| \[3\] | ABORT_ACK | This bit is set by the peer that acknowledged the incoming abort (the later of the two, in case of an imperfect race condition). The abort response handler should check this bit; if it is set, no new acknowledgement shall be issued. The bit is cleared when an initiator initiates a new abort. The initiator shall also ignore the state of this bit if it is intending to initiate a new abort cycle. |
| \[4\] | TX_ERR | Set if the recipient was not ready for the data. Cleared on read. |
| \[5\] | RX_ERR | Set if the recipient didn’t have data available for a read. Cleared on read. |

### MB_CLIENT_EV_STATUS

*Address: 0xe0019000 + 0xc = 0xe001900c*

Triggers if either *tx_err* or *rx_err* are asserted

<img src="images/mb-client-image-04-mb-client-ev-status.png" alt="MB_CLIENT_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**   | **Description**               |
|-----------|------------|-------------------------------|
| \[0\]     | AVAILABLE  | Level of the available event  |
| \[1\]     | ABORT_INIT | Level of the abort_init event |
| \[2\]     | ABORT_DONE | Level of the abort_done event |
| \[3\]     | ERROR      | Level of the error event      |

### MB_CLIENT_EV_PENDING

*Address: 0xe0019000 + 0x10 = 0xe0019010*

Triggers if either *tx_err* or *rx_err* are asserted

<img src="images/mb-client-image-05-mb-client-ev-pending.png" alt="MB_CLIENT_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | AVAILABLE | Triggers when the *done* signal was asserted by the corresponding peer |
| \[1\] | ABORT_INIT | Triggers when abort is asserted by the peer, and there is currently no abort in progress |
| \[2\] | ABORT_DONE | Triggers when a previously initiated abort is acknowledged by peer |
| \[3\] | ERROR | Triggers if either *tx_err* or *rx_err* are asserted |

### MB_CLIENT_EV_ENABLE

*Address: 0xe0019000 + 0x14 = 0xe0019014*

Triggers if either *tx_err* or *rx_err* are asserted

<img src="images/mb-client-image-06-mb-client-ev-enable.png" alt="MB_CLIENT_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**   | **Description**                          |
|-----------|------------|------------------------------------------|
| \[0\]     | AVAILABLE  | Write a 1 to enable the available Event  |
| \[1\]     | ABORT_INIT | Write a 1 to enable the abort_init Event |
| \[2\]     | ABORT_DONE | Write a 1 to enable the abort_done Event |
| \[3\]     | ERROR      | Write a 1 to enable the error Event      |

### MB_CLIENT_CONTROL

*Address: 0xe0019000 + 0x18 = 0xe0019018*

<img src="images/mb-client-image-07-mb-client-control.png" alt="MB_CLIENT_CONTROL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | ABORT | Write *1* to this field to both initiate and acknowledge an abort. Empties both FIFOs, asserts *aborting*, and prevents an interrupt from being generated by an incoming abort request. New reads & writes are ignored until *aborted* is asserted from the peer.<br>Writing a 1 to this bit triggers the function. |

### MB_CLIENT_DONE

*Address: 0xe0019000 + 0x1c = 0xe001901c*

<img src="images/mb-client-image-08-mb-client-done.png" alt="MB_CLIENT_DONE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | DONE | Writing a *1* to this field indicates to the corresponding peer that a full packet is done loading. There is no need to clear this register after writing.<br>Writing a 1 to this bit triggers the function. |
