# IRQARRAY

IrqArray provides a large bank of interrupts for SoC integration. It is different from e.g. the NVIC or CLINT in that the register bank is structured along page boundaries, so that the interrupt handler CSRs can be owned by a specific virtual memory process, instead of bouncing through a common handler and forcing an inter-process message to be generated to route interrupts to their final destination.

The incoming interrupt signals are assumed to be synchronized to aclk.

Priorities are enforced entirely through software; the handler must read the pending bits and decide which ones should be handled first.

The EventSource is an EventSourceFlex which can handle pulses and levels, as well as software triggers.

The interrupt pending bit is latched when the trigger goes high, and stays high until software clears the event. The trigger takes precedence over clearing, so if the interrupt source is not cleared prior to clearing the interrupt pending bit, the interrupt will trigger again.

status reflects the instantaneous value of the trigger.

A separate input line is provided so that software can induce an interrupt by writing to a soft-trigger bit.

## Register Listing for IRQARRAY0

| **Register** | **Address** |
|----|----|
| [IRQARRAY0_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-soft) | [0xe0004000](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-soft) |
| [IRQARRAY0_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-edge-triggered) | [0xe0004004](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-edge-triggered) |
| [IRQARRAY0_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-polarity) | [0xe0004008](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-polarity) |
| [IRQARRAY0_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-status) | [0xe000400c](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-status) |
| [IRQARRAY0_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-pending) | [0xe0004010](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-pending) |
| [IRQARRAY0_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-enable) | [0xe0004014](https://ci.betrusted.io/cramium-cpu/irqarray0.html#irqarray0-ev-enable) |

### IRQARRAY0_EV_SOFT

- Address: 0xe0004000 + 0x0 = 0xe0004000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-01-ev-soft.png" alt="IRQARRAY0_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY0_EV_EDGE_TRIGGERED

- Address: 0xe0004000 + 0x4 = 0xe0004004
- If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-02-ev-edge-triggered.png" alt="IRQARRAY0_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY0_EV_POLARITY

- Address: 0xe0004000 + 0x8 = 0xe0004008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-03-ev-polarity.png" alt="IRQARRAY0_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY0_EV_STATUS

- Address: 0xe0004000 + 0xc = 0xe000400c
- 1* when a “nc_b0s15” event occurs. This event uses an *EventSourceFlex* form of triggering*

<img src="images/irqarray-image-04-ev-status.png" alt="IRQARRAY0_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**     | **Description**                 |
|-----------|--------------|---------------------------------|
| \[0\]     | MDMAIRQ_DUPE | Level of the mdmairq_dupe event |
| \[1\]     | NC_B0S1      | Level of the nc_b0s1 event      |
| \[2\]     | NC_B0S2      | Level of the nc_b0s2 event      |
| \[3\]     | NC_B0S3      | Level of the nc_b0s3 event      |
| \[4\]     | NC_B0S4      | Level of the nc_b0s4 event      |
| \[5\]     | NC_B0S5      | Level of the nc_b0s5 event      |
| \[6\]     | NC_B0S6      | Level of the nc_b0s6 event      |
| \[7\]     | NC_B0S7      | Level of the nc_b0s7 event      |
| \[8\]     | NC_B0S8      | Level of the nc_b0s8 event      |
| \[9\]     | NC_B0S9      | Level of the nc_b0s9 event      |
| \[10\]    | NC_B0S10     | Level of the nc_b0s10 event     |
| \[11\]    | NC_B0S11     | Level of the nc_b0s11 event     |
| \[12\]    | NC_B0S12     | Level of the nc_b0s12 event     |
| \[13\]    | NC_B0S13     | Level of the nc_b0s13 event     |
| \[14\]    | NC_B0S14     | Level of the nc_b0s14 event     |
| \[15\]    | NC_B0S15     | Level of the nc_b0s15 event     |

### IRQARRAY0_EV_PENDING

- Address: 0xe0004000 + 0x10 = 0xe0004010
- 1 when a “nc_b0s15” event occurs. This event uses an EventSourceFlex form of triggering

<img src="images/irqarray-image-05-ev-pending.png" alt="IRQARRAY0_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | MDMAIRQ_DUPE | *1* when a “mdmairq_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B0S1 | *1* when a “nc_b0s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B0S2 | *1* when a “nc_b0s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B0S3 | *1* when a “nc_b0s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B0S4 | *1* when a “nc_b0s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B0S5 | *1* when a “nc_b0s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B0S6 | *1* when a “nc_b0s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B0S7 | *1* when a “nc_b0s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B0S8 | *1* when a “nc_b0s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B0S9 | *1* when a “nc_b0s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B0S10 | *1* when a “nc_b0s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B0S11 | *1* when a “nc_b0s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B0S12 | *1* when a “nc_b0s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B0S13 | *1* when a “nc_b0s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B0S14 | *1* when a “nc_b0s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B0S15 | *1* when a “nc_b0s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY0_EV_ENABLE

- Address: 0xe0004000 + 0x14 = 0xe0004014
- 1 when a “nc_b0s15” event occurs. This event uses an EventSourceFlex* *form of triggering

<img src="images/irqarray-image-06-ev-enable.png" alt="IRQARRAY0_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**     | **Description**                            |
|-----------|--------------|--------------------------------------------|
| \[0\]     | MDMAIRQ_DUPE | Write a 1 to enable the mdmairq_dupe Event |
| \[1\]     | NC_B0S1      | Write a 1 to enable the nc_b0s1 Event      |
| \[2\]     | NC_B0S2      | Write a 1 to enable the nc_b0s2 Event      |
| \[3\]     | NC_B0S3      | Write a 1 to enable the nc_b0s3 Event      |
| \[4\]     | NC_B0S4      | Write a 1 to enable the nc_b0s4 Event      |
| \[5\]     | NC_B0S5      | Write a 1 to enable the nc_b0s5 Event      |
| \[6\]     | NC_B0S6      | Write a 1 to enable the nc_b0s6 Event      |
| \[7\]     | NC_B0S7      | Write a 1 to enable the nc_b0s7 Event      |
| \[8\]     | NC_B0S8      | Write a 1 to enable the nc_b0s8 Event      |
| \[9\]     | NC_B0S9      | Write a 1 to enable the nc_b0s9 Event      |
| \[10\]    | NC_B0S10     | Write a 1 to enable the nc_b0s10 Event     |
| \[11\]    | NC_B0S11     | Write a 1 to enable the nc_b0s11 Event     |
| \[12\]    | NC_B0S12     | Write a 1 to enable the nc_b0s12 Event     |
| \[13\]    | NC_B0S13     | Write a 1 to enable the nc_b0s13 Event     |
| \[14\]    | NC_B0S14     | Write a 1 to enable the nc_b0s14 Event     |
| \[15\]    | NC_B0S15     | Write a 1 to enable the nc_b0s15 Event     |

## Register Listing for IRQARRAY1

| **Register** | **Address** |
|----|----|
| [IRQARRAY1_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-soft) | [0xe0005000](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-soft) |
| [IRQARRAY1_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-edge-triggered) | [0xe0005004](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-edge-triggered) |
| [IRQARRAY1_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-polarity) | [0xe0005008](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-polarity) |
| [IRQARRAY1_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-status) | [0xe000500c](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-status) |
| [IRQARRAY1_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-pending) | [0xe0005010](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-pending) |
| [IRQARRAY1_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-enable) | [0xe0005014](https://ci.betrusted.io/cramium-cpu/irqarray1.html#irqarray1-ev-enable) |

### IRQARRAY1_EV_SOFT

- Address: 0xe0005000 + 0x0 = 0xe0005000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-07-ev-soft.png" alt="IRQARRAY1_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY1_EV_EDGE_TRIGGERED

- Address: 0xe0005000 + 0x4 = 0xe0005004
- If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-08-ev-edge-triggered.png" alt="IRQARRAY1_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY1_EV_POLARITY

- Address: 0xe0005000 + 0x8 = 0xe0005008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-09-ev-polarity.png" alt="IRQARRAY1_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY1_EV_STATUS

- Address: 0xe0005000 + 0xc = 0xe000500c
- 1* *when a “nc_b1s15” event occurs. This event uses an EventSourceFlex* *form of triggering.

<img src="images/irqarray-image-10-ev-status.png" alt="IRQARRAY1_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | USBC_DUPE | Level of the usbc_dupe event |
| \[1\]     | NC_B1S1   | Level of the nc_b1s1 event   |
| \[2\]     | NC_B1S2   | Level of the nc_b1s2 event   |
| \[3\]     | NC_B1S3   | Level of the nc_b1s3 event   |
| \[4\]     | NC_B1S4   | Level of the nc_b1s4 event   |
| \[5\]     | NC_B1S5   | Level of the nc_b1s5 event   |
| \[6\]     | NC_B1S6   | Level of the nc_b1s6 event   |
| \[7\]     | NC_B1S7   | Level of the nc_b1s7 event   |
| \[8\]     | NC_B1S8   | Level of the nc_b1s8 event   |
| \[9\]     | NC_B1S9   | Level of the nc_b1s9 event   |
| \[10\]    | NC_B1S10  | Level of the nc_b1s10 event  |
| \[11\]    | NC_B1S11  | Level of the nc_b1s11 event  |
| \[12\]    | NC_B1S12  | Level of the nc_b1s12 event  |
| \[13\]    | NC_B1S13  | Level of the nc_b1s13 event  |
| \[14\]    | NC_B1S14  | Level of the nc_b1s14 event  |
| \[15\]    | NC_B1S15  | Level of the nc_b1s15 event  |

### IRQARRAY1_EV_PENDING

- Address: 0xe0005000 + 0x10 = 0xe0005010
- 1* *when a “nc_b1s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-11-ev-pending.png" alt="IRQARRAY1_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | USBC_DUPE | *1* when a “usbc_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B1S1 | *1* when a “nc_b1s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B1S2 | *1* when a “nc_b1s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B1S3 | *1* when a “nc_b1s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B1S4 | *1* when a “nc_b1s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B1S5 | *1* when a “nc_b1s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B1S6 | *1* when a “nc_b1s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B1S7 | *1* when a “nc_b1s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B1S8 | *1* when a “nc_b1s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B1S9 | *1* when a “nc_b1s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B1S10 | *1* when a “nc_b1s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B1S11 | *1* when a “nc_b1s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B1S12 | *1* when a “nc_b1s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B1S13 | *1* when a “nc_b1s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B1S14 | *1* when a “nc_b1s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B1S15 | *1* when a “nc_b1s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY1_EV_ENABLE

Address: 0xe0005000 + 0x14 = 0xe0005014

1 when a “nc_b1s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-12-ev-enable.png" alt="IRQARRAY1_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | USBC_DUPE | Write a 1 to enable the usbc_dupe Event |
| \[1\]     | NC_B1S1   | Write a 1 to enable the nc_b1s1 Event   |
| \[2\]     | NC_B1S2   | Write a 1 to enable the nc_b1s2 Event   |
| \[3\]     | NC_B1S3   | Write a 1 to enable the nc_b1s3 Event   |
| \[4\]     | NC_B1S4   | Write a 1 to enable the nc_b1s4 Event   |
| \[5\]     | NC_B1S5   | Write a 1 to enable the nc_b1s5 Event   |
| \[6\]     | NC_B1S6   | Write a 1 to enable the nc_b1s6 Event   |
| \[7\]     | NC_B1S7   | Write a 1 to enable the nc_b1s7 Event   |
| \[8\]     | NC_B1S8   | Write a 1 to enable the nc_b1s8 Event   |
| \[9\]     | NC_B1S9   | Write a 1 to enable the nc_b1s9 Event   |
| \[10\]    | NC_B1S10  | Write a 1 to enable the nc_b1s10 Event  |
| \[11\]    | NC_B1S11  | Write a 1 to enable the nc_b1s11 Event  |
| \[12\]    | NC_B1S12  | Write a 1 to enable the nc_b1s12 Event  |
| \[13\]    | NC_B1S13  | Write a 1 to enable the nc_b1s13 Event  |
| \[14\]    | NC_B1S14  | Write a 1 to enable the nc_b1s14 Event  |
| \[15\]    | NC_B1S15  | Write a 1 to enable the nc_b1s15 Event  |

## Register Listing for IRQARRAY10

| **Register** | **Address** |
|----|----|
| [IRQARRAY10_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-soft) | [0xe0006000](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-soft) |
| [IRQARRAY10_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-edge-triggered) | [0xe0006004](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-edge-triggered) |
| [IRQARRAY10_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-polarity) | [0xe0006008](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-polarity) |
| [IRQARRAY10_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-status) | [0xe000600c](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-status) |
| [IRQARRAY10_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-pending) | [0xe0006010](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-pending) |
| [IRQARRAY10_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-enable) | [0xe0006014](https://ci.betrusted.io/cramium-cpu/irqarray10.html#irqarray10-ev-enable) |

### IRQARRAY10_EV_SOFT

- Address: 0xe0006000 + 0x0 = 0xe0006000
- Software interrupt trigger register.
- Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY10_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY10_EV_EDGE_TRIGGERED

- Address: 0xe0006000 + 0x4 = 0xe0006004
- If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY10_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY10_EV_POLARITY

- Address: 0xe0006000 + 0x8 = 0xe0006008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered* *is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY10_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY10_EV_STATUS

- Address: 0xe0006000 + 0xc = 0xe000600c
- 1* *when a “nc_b10s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-16-ev-status.png" alt="IRQARRAY10_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | IOXIRQ    | Level of the ioxirq event    |
| \[1\]     | USBC      | Level of the usbc event      |
| \[2\]     | SDDCIRQ   | Level of the sddcirq event   |
| \[3\]     | PIOIRQ0   | Level of the pioirq0 event   |
| \[4\]     | PIOIRQ1   | Level of the pioirq1 event   |
| \[5\]     | PIOIRQ2   | Level of the pioirq2 event   |
| \[6\]     | PIOIRQ3   | Level of the pioirq3 event   |
| \[7\]     | NC_B10S7  | Level of the nc_b10s7 event  |
| \[8\]     | NC_B10S8  | Level of the nc_b10s8 event  |
| \[9\]     | NC_B10S9  | Level of the nc_b10s9 event  |
| \[10\]    | NC_B10S10 | Level of the nc_b10s10 event |
| \[11\]    | NC_B10S11 | Level of the nc_b10s11 event |
| \[12\]    | NC_B10S12 | Level of the nc_b10s12 event |
| \[13\]    | NC_B10S13 | Level of the nc_b10s13 event |
| \[14\]    | NC_B10S14 | Level of the nc_b10s14 event |
| \[15\]    | NC_B10S15 | Level of the nc_b10s15 event |

### IRQARRAY10_EV_PENDING

- Address: 0xe0006000 + 0x10 = 0xe0006010
- 1* *when a “nc_b10s15” event occurs. This event uses an EventSourceFlex* *form of triggering.

<img src="images/irqarray-image-17-ev-pending.png" alt="IRQARRAY10_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | IOXIRQ | *1* when a “ioxirq” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | USBC | *1* when a “usbc” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | SDDCIRQ | *1* when a “sddcirq” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | PIOIRQ0 | *1* when a “pioirq0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | PIOIRQ1 | *1* when a “pioirq1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | PIOIRQ2 | *1* when a “pioirq2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | PIOIRQ3 | *1* when a “pioirq3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B10S7 | *1* when a “nc_b10s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B10S8 | *1* when a “nc_b10s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B10S9 | *1* when a “nc_b10s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B10S10 | *1* when a “nc_b10s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B10S11 | *1* when a “nc_b10s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B10S12 | *1* when a “nc_b10s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B10S13 | *1* when a “nc_b10s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B10S14 | *1* when a “nc_b10s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B10S15 | *1* when a “nc_b10s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY10_EV_ENABLE

- Address: 0xe0006000 + 0x14 = 0xe0006014
- 1 when a “nc_b10s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-18-ev-enable.png" alt="IRQARRAY10_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | IOXIRQ    | Write a 1 to enable the ioxirq Event    |
| \[1\]     | USBC      | Write a 1 to enable the usbc Event      |
| \[2\]     | SDDCIRQ   | Write a 1 to enable the sddcirq Event   |
| \[3\]     | PIOIRQ0   | Write a 1 to enable the pioirq0 Event   |
| \[4\]     | PIOIRQ1   | Write a 1 to enable the pioirq1 Event   |
| \[5\]     | PIOIRQ2   | Write a 1 to enable the pioirq2 Event   |
| \[6\]     | PIOIRQ3   | Write a 1 to enable the pioirq3 Event   |
| \[7\]     | NC_B10S7  | Write a 1 to enable the nc_b10s7 Event  |
| \[8\]     | NC_B10S8  | Write a 1 to enable the nc_b10s8 Event  |
| \[9\]     | NC_B10S9  | Write a 1 to enable the nc_b10s9 Event  |
| \[10\]    | NC_B10S10 | Write a 1 to enable the nc_b10s10 Event |
| \[11\]    | NC_B10S11 | Write a 1 to enable the nc_b10s11 Event |
| \[12\]    | NC_B10S12 | Write a 1 to enable the nc_b10s12 Event |
| \[13\]    | NC_B10S13 | Write a 1 to enable the nc_b10s13 Event |
| \[14\]    | NC_B10S14 | Write a 1 to enable the nc_b10s14 Event |
| \[15\]    | NC_B10S15 | Write a 1 to enable the nc_b10s15 Event |

## Register Listing for IRQARRAY11

| **Register** | **Address** |
|----|----|
| [IRQARRAY11_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-soft) | [0xe0007000](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-soft) |
| [IRQARRAY11_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-edge-triggered) | [0xe0007004](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-edge-triggered) |
| [IRQARRAY11_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-polarity) | [0xe0007008](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-polarity) |
| [IRQARRAY11_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-status) | [0xe000700c](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-status) |
| [IRQARRAY11_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-pending) | [0xe0007010](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-pending) |
| [IRQARRAY11_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-enable) | [0xe0007014](https://ci.betrusted.io/cramium-cpu/irqarray11.html#irqarray11-ev-enable) |

### IRQARRAY11_EV_SOFT

- Address: 0xe0007000 + 0x0 = 0xe0007000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY11_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY11_EV_EDGE_TRIGGERED

- Address: 0xe0007000 + 0x4 = 0xe0007004
- If a bit is set to 1, then the hardware trigger is edge-triggered.

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY11_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY11_EV_POLARITY

- Address: 0xe0007000 + 0x8 = 0xe0007008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY11_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY11_EV_STATUS

- Address: 0xe0007000 + 0xc = 0xe000700c
- 1* when a “nc_b11s15” event occurs. This event uses an *EventSourceFlex* *form of triggering.

<img src="images/irqarray-image-19-ev-status.png" alt="IRQARRAY11_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**    | **Description**                |
|-----------|-------------|--------------------------------|
| \[0\]     | I2S_RX_DUPE | Level of the i2s_rx_dupe event |
| \[1\]     | I2S_TX_DUPE | Level of the i2s_tx_dupe event |
| \[2\]     | NC_B11S2    | Level of the nc_b11s2 event    |
| \[3\]     | NC_B11S3    | Level of the nc_b11s3 event    |
| \[4\]     | NC_B11S4    | Level of the nc_b11s4 event    |
| \[5\]     | NC_B11S5    | Level of the nc_b11s5 event    |
| \[6\]     | NC_B11S6    | Level of the nc_b11s6 event    |
| \[7\]     | NC_B11S7    | Level of the nc_b11s7 event    |
| \[8\]     | NC_B11S8    | Level of the nc_b11s8 event    |
| \[9\]     | NC_B11S9    | Level of the nc_b11s9 event    |
| \[10\]    | NC_B11S10   | Level of the nc_b11s10 event   |
| \[11\]    | NC_B11S11   | Level of the nc_b11s11 event   |
| \[12\]    | NC_B11S12   | Level of the nc_b11s12 event   |
| \[13\]    | NC_B11S13   | Level of the nc_b11s13 event   |
| \[14\]    | NC_B11S14   | Level of the nc_b11s14 event   |
| \[15\]    | NC_B11S15   | Level of the nc_b11s15 event   |

### IRQARRAY11_EV_PENDING

- Address: 0xe0007000 + 0x10 = 0xe0007010
- 1 when a “nc_b11s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-20-ev-pending.png" alt="IRQARRAY11_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | I2S_RX_DUPE | *1* when a “i2s_rx_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | I2S_TX_DUPE | *1* when a “i2s_tx_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B11S2 | *1* when a “nc_b11s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B11S3 | *1* when a “nc_b11s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B11S4 | *1* when a “nc_b11s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B11S5 | *1* when a “nc_b11s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B11S6 | *1* when a “nc_b11s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B11S7 | *1* when a “nc_b11s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B11S8 | *1* when a “nc_b11s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B11S9 | *1* when a “nc_b11s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B11S10 | *1* when a “nc_b11s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B11S11 | *1* when a “nc_b11s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B11S12 | *1* when a “nc_b11s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B11S13 | *1* when a “nc_b11s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B11S14 | *1* when a “nc_b11s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B11S15 | *1* when a “nc_b11s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY11_EV_ENABLE

- Address: 0xe0007000 + 0x14 = 0xe0007014
- 1* *when a “nc_b11s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-21-ev-enable.png" alt="IRQARRAY11_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**    | **Description**                           |
|-----------|-------------|-------------------------------------------|
| \[0\]     | I2S_RX_DUPE | Write a 1 to enable the i2s_rx_dupe Event |
| \[1\]     | I2S_TX_DUPE | Write a 1 to enable the i2s_tx_dupe Event |
| \[2\]     | NC_B11S2    | Write a 1 to enable the nc_b11s2 Event    |
| \[3\]     | NC_B11S3    | Write a 1 to enable the nc_b11s3 Event    |
| \[4\]     | NC_B11S4    | Write a 1 to enable the nc_b11s4 Event    |
| \[5\]     | NC_B11S5    | Write a 1 to enable the nc_b11s5 Event    |
| \[6\]     | NC_B11S6    | Write a 1 to enable the nc_b11s6 Event    |
| \[7\]     | NC_B11S7    | Write a 1 to enable the nc_b11s7 Event    |
| \[8\]     | NC_B11S8    | Write a 1 to enable the nc_b11s8 Event    |
| \[9\]     | NC_B11S9    | Write a 1 to enable the nc_b11s9 Event    |
| \[10\]    | NC_B11S10   | Write a 1 to enable the nc_b11s10 Event   |
| \[11\]    | NC_B11S11   | Write a 1 to enable the nc_b11s11 Event   |
| \[12\]    | NC_B11S12   | Write a 1 to enable the nc_b11s12 Event   |
| \[13\]    | NC_B11S13   | Write a 1 to enable the nc_b11s13 Event   |
| \[14\]    | NC_B11S14   | Write a 1 to enable the nc_b11s14 Event   |
| \[15\]    | NC_B11S15   | Write a 1 to enable the nc_b11s15 Event   |

## Register Listing for IRQARRAY12

| **Register** | **Address** |
|----|----|
| [IRQARRAY12_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-soft) | [0xe0008000](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-soft) |
| [IRQARRAY12_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-edge-triggered) | [0xe0008004](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-edge-triggered) |
| [IRQARRAY12_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-polarity) | [0xe0008008](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-polarity) |
| [IRQARRAY12_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-status) | [0xe000800c](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-status) |
| [IRQARRAY12_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-pending) | [0xe0008010](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-pending) |
| [IRQARRAY12_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-enable) | [0xe0008014](https://ci.betrusted.io/cramium-cpu/irqarray12.html#irqarray12-ev-enable) |

### IRQARRAY12_EV_SOFT

- Address: 0xe0008000 + 0x0 = 0xe0008000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY12_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY12_EV_EDGE_TRIGGERED

- Address: 0xe0008000 + 0x4 = 0xe0008004
- If a bit is set to 1, then the hardware trigger is edge-triggered.

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY12_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY12_EV_POLARITY

- Address: 0xe0008000 + 0x8 = 0xe0008008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY12_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY12_EV_STATUS

- Address: 0xe0008000 + 0xc = 0xe000800c
- 1* *when a “i2c3_err” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-22-ev-status.png" alt="IRQARRAY12_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | NC_B12S0  | Level of the nc_b12s0 event  |
| \[1\]     | NC_B12S1  | Level of the nc_b12s1 event  |
| \[2\]     | NC_B12S2  | Level of the nc_b12s2 event  |
| \[3\]     | NC_B12S3  | Level of the nc_b12s3 event  |
| \[4\]     | NC_B12S4  | Level of the nc_b12s4 event  |
| \[5\]     | NC_B12S5  | Level of the nc_b12s5 event  |
| \[6\]     | NC_B12S6  | Level of the nc_b12s6 event  |
| \[7\]     | NC_B12S7  | Level of the nc_b12s7 event  |
| \[8\]     | I2C0_NACK | Level of the i2c0_nack event |
| \[9\]     | I2C1_NACK | Level of the i2c1_nack event |
| \[10\]    | I2C2_NACK | Level of the i2c2_nack event |
| \[11\]    | I2C3_NACK | Level of the i2c3_nack event |
| \[12\]    | I2C0_ERR  | Level of the i2c0_err event  |
| \[13\]    | I2C1_ERR  | Level of the i2c1_err event  |
| \[14\]    | I2C2_ERR  | Level of the i2c2_err event  |
| \[15\]    | I2C3_ERR  | Level of the i2c3_err event  |

### IRQARRAY12_EV_PENDING

- Address: 0xe0008000 + 0x10 = 0xe0008010
- 1* *when a “i2c3_err” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-23-ev-pending.png" alt="IRQARRAY12_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | NC_B12S0 | *1* when a “nc_b12s0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B12S1 | *1* when a “nc_b12s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B12S2 | *1* when a “nc_b12s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B12S3 | *1* when a “nc_b12s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B12S4 | *1* when a “nc_b12s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B12S5 | *1* when a “nc_b12s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B12S6 | *1* when a “nc_b12s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B12S7 | *1* when a “nc_b12s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | I2C0_NACK | *1* when a “i2c0_nack” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | I2C1_NACK | *1* when a “i2c1_nack” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | I2C2_NACK | *1* when a “i2c2_nack” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | I2C3_NACK | *1* when a “i2c3_nack” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | I2C0_ERR | *1* when a “i2c0_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | I2C1_ERR | *1* when a “i2c1_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | I2C2_ERR | *1* when a “i2c2_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | I2C3_ERR | *1* when a “i2c3_err” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY12_EV_ENABLE

- Address: 0xe0008000 + 0x14 = 0xe0008014
- 1* *when a “i2c3_err” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-24-ev-enable.png" alt="IRQARRAY12_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | NC_B12S0  | Write a 1 to enable the nc_b12s0 Event  |
| \[1\]     | NC_B12S1  | Write a 1 to enable the nc_b12s1 Event  |
| \[2\]     | NC_B12S2  | Write a 1 to enable the nc_b12s2 Event  |
| \[3\]     | NC_B12S3  | Write a 1 to enable the nc_b12s3 Event  |
| \[4\]     | NC_B12S4  | Write a 1 to enable the nc_b12s4 Event  |
| \[5\]     | NC_B12S5  | Write a 1 to enable the nc_b12s5 Event  |
| \[6\]     | NC_B12S6  | Write a 1 to enable the nc_b12s6 Event  |
| \[7\]     | NC_B12S7  | Write a 1 to enable the nc_b12s7 Event  |
| \[8\]     | I2C0_NACK | Write a 1 to enable the i2c0_nack Event |
| \[9\]     | I2C1_NACK | Write a 1 to enable the i2c1_nack Event |
| \[10\]    | I2C2_NACK | Write a 1 to enable the i2c2_nack Event |
| \[11\]    | I2C3_NACK | Write a 1 to enable the i2c3_nack Event |
| \[12\]    | I2C0_ERR  | Write a 1 to enable the i2c0_err Event  |
| \[13\]    | I2C1_ERR  | Write a 1 to enable the i2c1_err Event  |
| \[14\]    | I2C2_ERR  | Write a 1 to enable the i2c2_err Event  |
| \[15\]    | I2C3_ERR  | Write a 1 to enable the i2c3_err Event  |

## Register Listing for IRQARRAY13

| **Register** | **Address** |
|----|----|
| [IRQARRAY13_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-soft) | [0xe0009000](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-soft) |
| [IRQARRAY13_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-edge-triggered) | [0xe0009004](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-edge-triggered) |
| [IRQARRAY13_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-polarity) | [0xe0009008](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-polarity) |
| [IRQARRAY13_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-status) | [0xe000900c](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-status) |
| [IRQARRAY13_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-pending) | [0xe0009010](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-pending) |
| [IRQARRAY13_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-enable) | [0xe0009014](https://ci.betrusted.io/cramium-cpu/irqarray13.html#irqarray13-ev-enable) |

### IRQARRAY13_EV_SOFT

- Address: 0xe0009000 + 0x0 = 0xe0009000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY13_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY13_EV_EDGE_TRIGGERED

- Address: 0xe0009000 + 0x4 = 0xe0009004
- If a bit is set to 1, then the hardware trigger is edge-triggered.

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY13_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY13_EV_POLARITY

- Address: 0xe0009000 + 0x8 = 0xe0009008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY13_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY13_EV_STATUS

- Address: 0xe0009000 + 0xc = 0xe000900c
- 1* *when a “nc_b13s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-25-ev-status.png" alt="IRQARRAY13_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**   | **Description**               |
|-----------|------------|-------------------------------|
| \[0\]     | CORESUBERR | Level of the coresuberr event |
| \[1\]     | SCEERR     | Level of the sceerr event     |
| \[2\]     | IFSUBERR   | Level of the ifsuberr event   |
| \[3\]     | SECIRQ     | Level of the secirq event     |
| \[4\]     | NC_B13S4   | Level of the nc_b13s4 event   |
| \[5\]     | NC_B13S5   | Level of the nc_b13s5 event   |
| \[6\]     | NC_B13S6   | Level of the nc_b13s6 event   |
| \[7\]     | NC_B13S7   | Level of the nc_b13s7 event   |
| \[8\]     | NC_B13S8   | Level of the nc_b13s8 event   |
| \[9\]     | NC_B13S9   | Level of the nc_b13s9 event   |
| \[10\]    | NC_B13S10  | Level of the nc_b13s10 event  |
| \[11\]    | NC_B13S11  | Level of the nc_b13s11 event  |
| \[12\]    | NC_B13S12  | Level of the nc_b13s12 event  |
| \[13\]    | NC_B13S13  | Level of the nc_b13s13 event  |
| \[14\]    | NC_B13S14  | Level of the nc_b13s14 event  |
| \[15\]    | NC_B13S15  | Level of the nc_b13s15 event  |

### IRQARRAY13_EV_PENDING

- Address: 0xe0009000 + 0x10 = 0xe0009010
- 1* *when a “nc_b13s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-26-ev-pending.png" alt="IRQARRAY13_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | CORESUBERR | *1* when a “coresuberr” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | SCEERR | *1* when a “sceerr” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | IFSUBERR | *1* when a “ifsuberr” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | SECIRQ | *1* when a “secirq” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B13S4 | *1* when a “nc_b13s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B13S5 | *1* when a “nc_b13s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B13S6 | *1* when a “nc_b13s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B13S7 | *1* when a “nc_b13s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B13S8 | *1* when a “nc_b13s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B13S9 | *1* when a “nc_b13s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B13S10 | *1* when a “nc_b13s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B13S11 | *1* when a “nc_b13s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B13S12 | *1* when a “nc_b13s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B13S13 | *1* when a “nc_b13s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B13S14 | *1* when a “nc_b13s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B13S15 | *1* when a “nc_b13s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY13_EV_ENABLE

- Address: 0xe0009000 + 0x14 = 0xe0009014
- 1* *when a “nc_b13s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-27-ev-enable.png" alt="IRQARRAY13_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**   | **Description**                          |
|-----------|------------|------------------------------------------|
| \[0\]     | CORESUBERR | Write a 1 to enable the coresuberr Event |
| \[1\]     | SCEERR     | Write a 1 to enable the sceerr Event     |
| \[2\]     | IFSUBERR   | Write a 1 to enable the ifsuberr Event   |
| \[3\]     | SECIRQ     | Write a 1 to enable the secirq Event     |
| \[4\]     | NC_B13S4   | Write a 1 to enable the nc_b13s4 Event   |
| \[5\]     | NC_B13S5   | Write a 1 to enable the nc_b13s5 Event   |
| \[6\]     | NC_B13S6   | Write a 1 to enable the nc_b13s6 Event   |
| \[7\]     | NC_B13S7   | Write a 1 to enable the nc_b13s7 Event   |
| \[8\]     | NC_B13S8   | Write a 1 to enable the nc_b13s8 Event   |
| \[9\]     | NC_B13S9   | Write a 1 to enable the nc_b13s9 Event   |
| \[10\]    | NC_B13S10  | Write a 1 to enable the nc_b13s10 Event  |
| \[11\]    | NC_B13S11  | Write a 1 to enable the nc_b13s11 Event  |
| \[12\]    | NC_B13S12  | Write a 1 to enable the nc_b13s12 Event  |
| \[13\]    | NC_B13S13  | Write a 1 to enable the nc_b13s13 Event  |
| \[14\]    | NC_B13S14  | Write a 1 to enable the nc_b13s14 Event  |
| \[15\]    | NC_B13S15  | Write a 1 to enable the nc_b13s15 Event  |

## Register Listing for IRQARRAY14

| **Register** | **Address** |
|----|----|
| [IRQARRAY14_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-soft) | [0xe000a000](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-soft) |
| [IRQARRAY14_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-edge-triggered) | [0xe000a004](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-edge-triggered) |
| [IRQARRAY14_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-polarity) | [0xe000a008](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-polarity) |
| [IRQARRAY14_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-status) | [0xe000a00c](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-status) |
| [IRQARRAY14_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-pending) | [0xe000a010](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-pending) |
| [IRQARRAY14_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-enable) | [0xe000a014](https://ci.betrusted.io/cramium-cpu/irqarray14.html#irqarray14-ev-enable) |

### IRQARRAY14_EV_SOFT

- Address: 0xe000a000 + 0x0 = 0xe000a000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY14_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY14_EV_EDGE_TRIGGERED

- Address: 0xe000a000 + 0x4 = 0xe000a004
- If a bit is set to 1, then the hardware trigger is edge-triggered.

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY14_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY14_EV_POLARITY

- Address: 0xe000a000 + 0x8 = 0xe000a008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY14_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY14_EV_STATUS

- Address: 0xe000a000 + 0xc = 0xe000a00c
- 1* *when a “nc_b14s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-28-ev-status.png" alt="IRQARRAY14_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**           | **Description**                       |
|-----------|--------------------|---------------------------------------|
| \[0\]     | UART2_RX_DUPE      | Level of the uart2_rx_dupe event      |
| \[1\]     | UART2_TX_DUPE      | Level of the uart2_tx_dupe event      |
| \[2\]     | UART2_RX_CHAR_DUPE | Level of the uart2_rx_char_dupe event |
| \[3\]     | UART2_ERR_DUPE     | Level of the uart2_err_dupe event     |
| \[4\]     | UART3_RX_DUPE      | Level of the uart3_rx_dupe event      |
| \[5\]     | UART3_TX_DUPE      | Level of the uart3_tx_dupe event      |
| \[6\]     | UART3_RX_CHAR_DUPE | Level of the uart3_rx_char_dupe event |
| \[7\]     | UART3_ERR_DUPE     | Level of the uart3_err_dupe event     |
| \[8\]     | NC_B14S8           | Level of the nc_b14s8 event           |
| \[9\]     | NC_B14S9           | Level of the nc_b14s9 event           |
| \[10\]    | NC_B14S10          | Level of the nc_b14s10 event          |
| \[11\]    | NC_B14S11          | Level of the nc_b14s11 event          |
| \[12\]    | NC_B14S12          | Level of the nc_b14s12 event          |
| \[13\]    | NC_B14S13          | Level of the nc_b14s13 event          |
| \[14\]    | NC_B14S14          | Level of the nc_b14s14 event          |
| \[15\]    | NC_B14S15          | Level of the nc_b14s15 event          |

### IRQARRAY14_EV_PENDING

- Address: 0xe000a000 + 0x10 = 0xe000a010
- 1* *when a “nc_b14s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-29-ev-pending.png" alt="IRQARRAY14_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | UART2_RX_DUPE | *1* when a “uart2_rx_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | UART2_TX_DUPE | *1* when a “uart2_tx_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | UART2_RX_CHAR_DUPE | *1* when a “uart2_rx_char_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | UART2_ERR_DUPE | *1* when a “uart2_err_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | UART3_RX_DUPE | *1* when a “uart3_rx_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | UART3_TX_DUPE | *1* when a “uart3_tx_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | UART3_RX_CHAR_DUPE | *1* when a “uart3_rx_char_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | UART3_ERR_DUPE | *1* when a “uart3_err_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B14S8 | *1* when a “nc_b14s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B14S9 | *1* when a “nc_b14s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B14S10 | *1* when a “nc_b14s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B14S11 | *1* when a “nc_b14s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B14S12 | *1* when a “nc_b14s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B14S13 | *1* when a “nc_b14s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B14S14 | *1* when a “nc_b14s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B14S15 | *1* when a “nc_b14s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY14_EV_ENABLE

- Address: 0xe000a000 + 0x14 = 0xe000a014
- 1* *when a “nc_b14s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-30-ev-enable.png" alt="IRQARRAY14_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | UART2_RX_DUPE | Write a 1 to enable the uart2_rx_dupe Event |
| \[1\] | UART2_TX_DUPE | Write a 1 to enable the uart2_tx_dupe Event |
| \[2\] | UART2_RX_CHAR_DUPE | Write a 1 to enable the uart2_rx_char_dupe Event |
| \[3\] | UART2_ERR_DUPE | Write a 1 to enable the uart2_err_dupe Event |
| \[4\] | UART3_RX_DUPE | Write a 1 to enable the uart3_rx_dupe Event |
| \[5\] | UART3_TX_DUPE | Write a 1 to enable the uart3_tx_dupe Event |
| \[6\] | UART3_RX_CHAR_DUPE | Write a 1 to enable the uart3_rx_char_dupe Event |
| \[7\] | UART3_ERR_DUPE | Write a 1 to enable the uart3_err_dupe Event |
| \[8\] | NC_B14S8 | Write a 1 to enable the nc_b14s8 Event |
| \[9\] | NC_B14S9 | Write a 1 to enable the nc_b14s9 Event |
| \[10\] | NC_B14S10 | Write a 1 to enable the nc_b14s10 Event |
| \[11\] | NC_B14S11 | Write a 1 to enable the nc_b14s11 Event |
| \[12\] | NC_B14S12 | Write a 1 to enable the nc_b14s12 Event |
| \[13\] | NC_B14S13 | Write a 1 to enable the nc_b14s13 Event |
| \[14\] | NC_B14S14 | Write a 1 to enable the nc_b14s14 Event |
| \[15\] | NC_B14S15 | Write a 1 to enable the nc_b14s15 Event |

## Register Listing for IRQARRAY15

| **Register** | **Address** |
|----|----|
| [IRQARRAY15_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-soft) | [0xe000b000](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-soft) |
| [IRQARRAY15_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-edge-triggered) | [0xe000b004](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-edge-triggered) |
| [IRQARRAY15_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-polarity) | [0xe000b008](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-polarity) |
| [IRQARRAY15_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-status) | [0xe000b00c](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-status) |
| [IRQARRAY15_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-pending) | [0xe000b010](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-pending) |
| [IRQARRAY15_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-enable) | [0xe000b014](https://ci.betrusted.io/cramium-cpu/irqarray15.html#irqarray15-ev-enable) |

### IRQARRAY15_EV_SOFT

- Address: 0xe000b000 + 0x0 = 0xe000b000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY15_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY15_EV_EDGE_TRIGGERED

- Address: 0xe000b000 + 0x4 = 0xe000b004
- If a bit is set to 1, then the hardware trigger is edge-triggered.

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY15_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY15_EV_POLARITY

- Address: 0xe000b000 + 0x8 = 0xe000b008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY15_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY15_EV_STATUS

- Address: 0xe000b000 + 0xc = 0xe000b00c
- 1* *when a “nc_b15s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-31-ev-status.png" alt="IRQARRAY15_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | SEC0      | Level of the sec0 event      |
| \[1\]     | NC_B15S1  | Level of the nc_b15s1 event  |
| \[2\]     | NC_B15S2  | Level of the nc_b15s2 event  |
| \[3\]     | NC_B15S3  | Level of the nc_b15s3 event  |
| \[4\]     | NC_B15S4  | Level of the nc_b15s4 event  |
| \[5\]     | NC_B15S5  | Level of the nc_b15s5 event  |
| \[6\]     | NC_B15S6  | Level of the nc_b15s6 event  |
| \[7\]     | NC_B15S7  | Level of the nc_b15s7 event  |
| \[8\]     | NC_B15S8  | Level of the nc_b15s8 event  |
| \[9\]     | NC_B15S9  | Level of the nc_b15s9 event  |
| \[10\]    | NC_B15S10 | Level of the nc_b15s10 event |
| \[11\]    | NC_B15S11 | Level of the nc_b15s11 event |
| \[12\]    | NC_B15S12 | Level of the nc_b15s12 event |
| \[13\]    | NC_B15S13 | Level of the nc_b15s13 event |
| \[14\]    | NC_B15S14 | Level of the nc_b15s14 event |
| \[15\]    | NC_B15S15 | Level of the nc_b15s15 event |

### IRQARRAY15_EV_PENDING

- Address: 0xe000b000 + 0x10 = 0xe000b010
- 1 when a “nc_b15s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-32-ev-pending.png" alt="IRQARRAY15_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | SEC0 | *1* when a “sec0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B15S1 | *1* when a “nc_b15s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B15S2 | *1* when a “nc_b15s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B15S3 | *1* when a “nc_b15s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B15S4 | *1* when a “nc_b15s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B15S5 | *1* when a “nc_b15s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B15S6 | *1* when a “nc_b15s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B15S7 | *1* when a “nc_b15s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B15S8 | *1* when a “nc_b15s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B15S9 | *1* when a “nc_b15s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B15S10 | *1* when a “nc_b15s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B15S11 | *1* when a “nc_b15s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B15S12 | *1* when a “nc_b15s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B15S13 | *1* when a “nc_b15s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B15S14 | *1* when a “nc_b15s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B15S15 | *1* when a “nc_b15s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY15_EV_ENABLE

- Address: 0xe000b000 + 0x14 = 0xe000b014
- 1* *when a “nc_b15s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-33-ev-enable.png" alt="IRQARRAY15_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | SEC0      | Write a 1 to enable the sec0 Event      |
| \[1\]     | NC_B15S1  | Write a 1 to enable the nc_b15s1 Event  |
| \[2\]     | NC_B15S2  | Write a 1 to enable the nc_b15s2 Event  |
| \[3\]     | NC_B15S3  | Write a 1 to enable the nc_b15s3 Event  |
| \[4\]     | NC_B15S4  | Write a 1 to enable the nc_b15s4 Event  |
| \[5\]     | NC_B15S5  | Write a 1 to enable the nc_b15s5 Event  |
| \[6\]     | NC_B15S6  | Write a 1 to enable the nc_b15s6 Event  |
| \[7\]     | NC_B15S7  | Write a 1 to enable the nc_b15s7 Event  |
| \[8\]     | NC_B15S8  | Write a 1 to enable the nc_b15s8 Event  |
| \[9\]     | NC_B15S9  | Write a 1 to enable the nc_b15s9 Event  |
| \[10\]    | NC_B15S10 | Write a 1 to enable the nc_b15s10 Event |
| \[11\]    | NC_B15S11 | Write a 1 to enable the nc_b15s11 Event |
| \[12\]    | NC_B15S12 | Write a 1 to enable the nc_b15s12 Event |
| \[13\]    | NC_B15S13 | Write a 1 to enable the nc_b15s13 Event |
| \[14\]    | NC_B15S14 | Write a 1 to enable the nc_b15s14 Event |
| \[15\]    | NC_B15S15 | Write a 1 to enable the nc_b15s15 Event |

## Register Listing for IRQARRAY16

| **Register** | **Address** |
|----|----|
| [IRQARRAY16_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-soft) | [0xe000c000](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-soft) |
| [IRQARRAY16_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-edge-triggered) | [0xe000c004](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-edge-triggered) |
| [IRQARRAY16_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-polarity) | [0xe000c008](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-polarity) |
| [IRQARRAY16_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-status) | [0xe000c00c](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-status) |
| [IRQARRAY16_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-pending) | [0xe000c010](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-pending) |
| [IRQARRAY16_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-enable) | [0xe000c014](https://ci.betrusted.io/cramium-cpu/irqarray16.html#irqarray16-ev-enable) |

### IRQARRAY16_EV_SOFT

- Address: 0xe000c000 + 0x0 = 0xe000c000
- Software interrupt trigger register.
- Bits set to 1 will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.
- Software is responsible for clearing the register to 0.
- Repeated 1 writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY16_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY16_EV_EDGE_TRIGGERED

- Address: 0xe000c000 + 0x4 = 0xe000c004
- If a bit is set to 1, then the hardware trigger is edge-triggered.

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY16_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY16_EV_POLARITY

- Address: 0xe000c000 + 0x8 = 0xe000c008
- If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if edge_triggered is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY16_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY16_EV_STATUS

- Address: 0xe000c000 + 0xc = 0xe000c00c
- 1* *when a “nc_b16s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-34-ev-status.png" alt="IRQARRAY16_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | NC_B16S0  | Level of the nc_b16s0 event  |
| \[1\]     | NC_B16S1  | Level of the nc_b16s1 event  |
| \[2\]     | NC_B16S2  | Level of the nc_b16s2 event  |
| \[3\]     | NC_B16S3  | Level of the nc_b16s3 event  |
| \[4\]     | NC_B16S4  | Level of the nc_b16s4 event  |
| \[5\]     | NC_B16S5  | Level of the nc_b16s5 event  |
| \[6\]     | NC_B16S6  | Level of the nc_b16s6 event  |
| \[7\]     | NC_B16S7  | Level of the nc_b16s7 event  |
| \[8\]     | NC_B16S8  | Level of the nc_b16s8 event  |
| \[9\]     | NC_B16S9  | Level of the nc_b16s9 event  |
| \[10\]    | NC_B16S10 | Level of the nc_b16s10 event |
| \[11\]    | NC_B16S11 | Level of the nc_b16s11 event |
| \[12\]    | NC_B16S12 | Level of the nc_b16s12 event |
| \[13\]    | NC_B16S13 | Level of the nc_b16s13 event |
| \[14\]    | NC_B16S14 | Level of the nc_b16s14 event |
| \[15\]    | NC_B16S15 | Level of the nc_b16s15 event |

### IRQARRAY16_EV_PENDING

- Address: 0xe000c000 + 0x10 = 0xe000c010
- 1* *when a “nc_b16s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-35-ev-pending.png" alt="IRQARRAY16_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | NC_B16S0 | *1* when a “nc_b16s0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B16S1 | *1* when a “nc_b16s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B16S2 | *1* when a “nc_b16s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B16S3 | *1* when a “nc_b16s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B16S4 | *1* when a “nc_b16s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B16S5 | *1* when a “nc_b16s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B16S6 | *1* when a “nc_b16s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B16S7 | *1* when a “nc_b16s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B16S8 | *1* when a “nc_b16s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B16S9 | *1* when a “nc_b16s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B16S10 | *1* when a “nc_b16s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B16S11 | *1* when a “nc_b16s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B16S12 | *1* when a “nc_b16s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B16S13 | *1* when a “nc_b16s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B16S14 | *1* when a “nc_b16s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B16S15 | *1* when a “nc_b16s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY16_EV_ENABLE

- Address: 0xe000c000 + 0x14 = 0xe000c014
- 1 when a “nc_b16s15” event occurs. This event uses an EventSourceFlex form of triggering.

<img src="images/irqarray-image-36-ev-enable.png" alt="IRQARRAY16_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | NC_B16S0  | Write a 1 to enable the nc_b16s0 Event  |
| \[1\]     | NC_B16S1  | Write a 1 to enable the nc_b16s1 Event  |
| \[2\]     | NC_B16S2  | Write a 1 to enable the nc_b16s2 Event  |
| \[3\]     | NC_B16S3  | Write a 1 to enable the nc_b16s3 Event  |
| \[4\]     | NC_B16S4  | Write a 1 to enable the nc_b16s4 Event  |
| \[5\]     | NC_B16S5  | Write a 1 to enable the nc_b16s5 Event  |
| \[6\]     | NC_B16S6  | Write a 1 to enable the nc_b16s6 Event  |
| \[7\]     | NC_B16S7  | Write a 1 to enable the nc_b16s7 Event  |
| \[8\]     | NC_B16S8  | Write a 1 to enable the nc_b16s8 Event  |
| \[9\]     | NC_B16S9  | Write a 1 to enable the nc_b16s9 Event  |
| \[10\]    | NC_B16S10 | Write a 1 to enable the nc_b16s10 Event |
| \[11\]    | NC_B16S11 | Write a 1 to enable the nc_b16s11 Event |
| \[12\]    | NC_B16S12 | Write a 1 to enable the nc_b16s12 Event |
| \[13\]    | NC_B16S13 | Write a 1 to enable the nc_b16s13 Event |
| \[14\]    | NC_B16S14 | Write a 1 to enable the nc_b16s14 Event |
| \[15\]    | NC_B16S15 | Write a 1 to enable the nc_b16s15 Event |

## Register Listing for IRQARRAY17

| **Register** | **Address** |
|----|----|
| [IRQARRAY17_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-soft) | [0xe000d000](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-soft) |
| [IRQARRAY17_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-edge-triggered) | [0xe000d004](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-edge-triggered) |
| [IRQARRAY17_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-polarity) | [0xe000d008](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-polarity) |
| [IRQARRAY17_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-status) | [0xe000d00c](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-status) |
| [IRQARRAY17_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-pending) | [0xe000d010](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-pending) |
| [IRQARRAY17_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-enable) | [0xe000d014](https://ci.betrusted.io/cramium-cpu/irqarray17.html#irqarray17-ev-enable) |

### IRQARRAY16_EV_SOFT

*Address: 0xe000d000 + 0x0 = 0xe000d000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY16_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY17_EV_EDGE_TRIGGERED

*Address: 0xe000d000 + 0x4 = 0xe000d004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY17_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY17_EV_POLARITY

*Address: 0xe000d000 + 0x8 = 0xe000d008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY17_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY17_EV_STATUS

*Address: 0xe000d000 + 0xc = 0xe000d00c*

*1* when a “nc_b17s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-37-ev-status.png" alt="IRQARRAY17_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | NC_B17S0  | Level of the nc_b17s0 event  |
| \[1\]     | NC_B17S1  | Level of the nc_b17s1 event  |
| \[2\]     | NC_B17S2  | Level of the nc_b17s2 event  |
| \[3\]     | NC_B17S3  | Level of the nc_b17s3 event  |
| \[4\]     | NC_B17S4  | Level of the nc_b17s4 event  |
| \[5\]     | NC_B17S5  | Level of the nc_b17s5 event  |
| \[6\]     | NC_B17S6  | Level of the nc_b17s6 event  |
| \[7\]     | NC_B17S7  | Level of the nc_b17s7 event  |
| \[8\]     | NC_B17S8  | Level of the nc_b17s8 event  |
| \[9\]     | NC_B17S9  | Level of the nc_b17s9 event  |
| \[10\]    | NC_B17S10 | Level of the nc_b17s10 event |
| \[11\]    | NC_B17S11 | Level of the nc_b17s11 event |
| \[12\]    | NC_B17S12 | Level of the nc_b17s12 event |
| \[13\]    | NC_B17S13 | Level of the nc_b17s13 event |
| \[14\]    | NC_B17S14 | Level of the nc_b17s14 event |
| \[15\]    | NC_B17S15 | Level of the nc_b17s15 event |

### IRQARRAY17_EV_PENDING

*Address: 0xe000d000 + 0x10 = 0xe000d010*

*1* when a “nc_b17s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-38-ev-pending.png" alt="IRQARRAY17_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | NC_B17S0 | *1* when a “nc_b17s0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B17S1 | *1* when a “nc_b17s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B17S2 | *1* when a “nc_b17s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B17S3 | *1* when a “nc_b17s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B17S4 | *1* when a “nc_b17s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B17S5 | *1* when a “nc_b17s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B17S6 | *1* when a “nc_b17s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B17S7 | *1* when a “nc_b17s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B17S8 | *1* when a “nc_b17s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B17S9 | *1* when a “nc_b17s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B17S10 | *1* when a “nc_b17s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B17S11 | *1* when a “nc_b17s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B17S12 | *1* when a “nc_b17s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B17S13 | *1* when a “nc_b17s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B17S14 | *1* when a “nc_b17s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B17S15 | *1* when a “nc_b17s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY17_EV_ENABLE

*Address: 0xe000d000 + 0x14 = 0xe000d014*

*1* when a “nc_b17s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-39-ev-enable.png" alt="IRQARRAY17_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | NC_B17S0  | Write a 1 to enable the nc_b17s0 Event  |
| \[1\]     | NC_B17S1  | Write a 1 to enable the nc_b17s1 Event  |
| \[2\]     | NC_B17S2  | Write a 1 to enable the nc_b17s2 Event  |
| \[3\]     | NC_B17S3  | Write a 1 to enable the nc_b17s3 Event  |
| \[4\]     | NC_B17S4  | Write a 1 to enable the nc_b17s4 Event  |
| \[5\]     | NC_B17S5  | Write a 1 to enable the nc_b17s5 Event  |
| \[6\]     | NC_B17S6  | Write a 1 to enable the nc_b17s6 Event  |
| \[7\]     | NC_B17S7  | Write a 1 to enable the nc_b17s7 Event  |
| \[8\]     | NC_B17S8  | Write a 1 to enable the nc_b17s8 Event  |
| \[9\]     | NC_B17S9  | Write a 1 to enable the nc_b17s9 Event  |
| \[10\]    | NC_B17S10 | Write a 1 to enable the nc_b17s10 Event |
| \[11\]    | NC_B17S11 | Write a 1 to enable the nc_b17s11 Event |
| \[12\]    | NC_B17S12 | Write a 1 to enable the nc_b17s12 Event |
| \[13\]    | NC_B17S13 | Write a 1 to enable the nc_b17s13 Event |
| \[14\]    | NC_B17S14 | Write a 1 to enable the nc_b17s14 Event |
| \[15\]    | NC_B17S15 | Write a 1 to enable the nc_b17s15 Event |

## Register Listing for IRQARRAY18

| **Register** | **Address** |
|----|----|
| [IRQARRAY18_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-soft) | [0xe000e000](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-soft) |
| [IRQARRAY18_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-edge-triggered) | [0xe000e004](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-edge-triggered) |
| [IRQARRAY18_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-polarity) | [0xe000e008](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-polarity) |
| [IRQARRAY18_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-status) | [0xe000e00c](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-status) |
| [IRQARRAY18_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-pending) | [0xe000e010](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-pending) |
| [IRQARRAY18_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-enable) | [0xe000e014](https://ci.betrusted.io/cramium-cpu/irqarray18.html#irqarray18-ev-enable) |

### IRQARRAY18_EV_SOFT

*Address: 0xe000e000 + 0x0 = 0xe000e000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY18_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY18_EV_EDGE_TRIGGERED

*Address: 0xe000e000 + 0x4 = 0xe000e004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY18_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY18_EV_POLARITY

*Address: 0xe000e000 + 0x8 = 0xe000e008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY18_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY18_EV_STATUS

*Address: 0xe000e000 + 0xc = 0xe000e00c*

*1* when a “nc_b18s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-40-ev-status.png" alt="IRQARRAY18_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**     | **Description**                 |
|-----------|--------------|---------------------------------|
| \[0\]     | PIOIRQ0_DUPE | Level of the pioirq0_dupe event |
| \[1\]     | PIOIRQ1_DUPE | Level of the pioirq1_dupe event |
| \[2\]     | PIOIRQ2_DUPE | Level of the pioirq2_dupe event |
| \[3\]     | PIOIRQ3_DUPE | Level of the pioirq3_dupe event |
| \[4\]     | NC_B18S4     | Level of the nc_b18s4 event     |
| \[5\]     | NC_B18S5     | Level of the nc_b18s5 event     |
| \[6\]     | NC_B18S6     | Level of the nc_b18s6 event     |
| \[7\]     | NC_B18S7     | Level of the nc_b18s7 event     |
| \[8\]     | NC_B18S8     | Level of the nc_b18s8 event     |
| \[9\]     | NC_B18S9     | Level of the nc_b18s9 event     |
| \[10\]    | NC_B18S10    | Level of the nc_b18s10 event    |
| \[11\]    | NC_B18S11    | Level of the nc_b18s11 event    |
| \[12\]    | NC_B18S12    | Level of the nc_b18s12 event    |
| \[13\]    | NC_B18S13    | Level of the nc_b18s13 event    |
| \[14\]    | NC_B18S14    | Level of the nc_b18s14 event    |
| \[15\]    | NC_B18S15    | Level of the nc_b18s15 event    |

### IRQARRAY18_EV_PENDING

*Address: 0xe000e000 + 0x10 = 0xe000e010*

*1* when a “nc_b18s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-41-ev-pending.png" alt="IRQARRAY18_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | PIOIRQ0_DUPE | *1* when a “pioirq0_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | PIOIRQ1_DUPE | *1* when a “pioirq1_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | PIOIRQ2_DUPE | *1* when a “pioirq2_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | PIOIRQ3_DUPE | *1* when a “pioirq3_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B18S4 | *1* when a “nc_b18s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B18S5 | *1* when a “nc_b18s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B18S6 | *1* when a “nc_b18s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B18S7 | *1* when a “nc_b18s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B18S8 | *1* when a “nc_b18s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B18S9 | *1* when a “nc_b18s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B18S10 | *1* when a “nc_b18s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B18S11 | *1* when a “nc_b18s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B18S12 | *1* when a “nc_b18s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B18S13 | *1* when a “nc_b18s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B18S14 | *1* when a “nc_b18s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B18S15 | *1* when a “nc_b18s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY18_EV_ENABLE

*Address: 0xe000e000 + 0x14 = 0xe000e014*

*1* when a “nc_b18s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-42-ev-enable.png" alt="IRQARRAY18_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**     | **Description**                            |
|-----------|--------------|--------------------------------------------|
| \[0\]     | PIOIRQ0_DUPE | Write a 1 to enable the pioirq0_dupe Event |
| \[1\]     | PIOIRQ1_DUPE | Write a 1 to enable the pioirq1_dupe Event |
| \[2\]     | PIOIRQ2_DUPE | Write a 1 to enable the pioirq2_dupe Event |
| \[3\]     | PIOIRQ3_DUPE | Write a 1 to enable the pioirq3_dupe Event |
| \[4\]     | NC_B18S4     | Write a 1 to enable the nc_b18s4 Event     |
| \[5\]     | NC_B18S5     | Write a 1 to enable the nc_b18s5 Event     |
| \[6\]     | NC_B18S6     | Write a 1 to enable the nc_b18s6 Event     |
| \[7\]     | NC_B18S7     | Write a 1 to enable the nc_b18s7 Event     |
| \[8\]     | NC_B18S8     | Write a 1 to enable the nc_b18s8 Event     |
| \[9\]     | NC_B18S9     | Write a 1 to enable the nc_b18s9 Event     |
| \[10\]    | NC_B18S10    | Write a 1 to enable the nc_b18s10 Event    |
| \[11\]    | NC_B18S11    | Write a 1 to enable the nc_b18s11 Event    |
| \[12\]    | NC_B18S12    | Write a 1 to enable the nc_b18s12 Event    |
| \[13\]    | NC_B18S13    | Write a 1 to enable the nc_b18s13 Event    |
| \[14\]    | NC_B18S14    | Write a 1 to enable the nc_b18s14 Event    |
| \[15\]    | NC_B18S15    | Write a 1 to enable the nc_b18s15 Event    |

## Register Listing for IRQARRAY19

| **Register** | **Address** |
|----|----|
| [IRQARRAY19_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-soft) | [0xe000f000](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-soft) |
| [IRQARRAY19_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-edge-triggered) | [0xe000f004](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-edge-triggered) |
| [IRQARRAY19_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-polarity) | [0xe000f008](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-polarity) |
| [IRQARRAY19_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-status) | [0xe000f00c](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-status) |
| [IRQARRAY19_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-pending) | [0xe000f010](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-pending) |
| [IRQARRAY19_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-enable) | [0xe000f014](https://ci.betrusted.io/cramium-cpu/irqarray19.html#irqarray19-ev-enable) |

### IRQARRAY19_EV_SOFT

*Address: 0xe000f000 + 0x0 = 0xe000f000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY19_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY19_EV_EDGE_TRIGGERED

*Address: 0xe000f000 + 0x4 = 0xe000f004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY19_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY19_EV_POLARITY

*Address: 0xe000f000 + 0x8 = 0xe000f008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY19_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY19_EV_STATUS

*Address: 0xe000f000 + 0xc = 0xe000f00c*

*1* when a “nc_b19s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-43-ev-status.png" alt="IRQARRAY19_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | MBOX_IRQ_AVAILABLE_DUPE | Level of the mbox_irq_available_dupe event |
| \[1\] | MBOX_IRQ_ABORT_INIT_DUPE | Level of the mbox_irq_abort_init_dupe event |
| \[2\] | MBOX_IRQ_DONE_DUPE | Level of the mbox_irq_done_dupe event |
| \[3\] | MBOX_IRQ_ERROR_DUPE | Level of the mbox_irq_error_dupe event |
| \[4\] | NC_B19S4 | Level of the nc_b19s4 event |
| \[5\] | NC_B19S5 | Level of the nc_b19s5 event |
| \[6\] | NC_B19S6 | Level of the nc_b19s6 event |
| \[7\] | NC_B19S7 | Level of the nc_b19s7 event |
| \[8\] | NC_B19S8 | Level of the nc_b19s8 event |
| \[9\] | NC_B19S9 | Level of the nc_b19s9 event |
| \[10\] | NC_B19S10 | Level of the nc_b19s10 event |
| \[11\] | NC_B19S11 | Level of the nc_b19s11 event |
| \[12\] | NC_B19S12 | Level of the nc_b19s12 event |
| \[13\] | NC_B19S13 | Level of the nc_b19s13 event |
| \[14\] | NC_B19S14 | Level of the nc_b19s14 event |
| \[15\] | NC_B19S15 | Level of the nc_b19s15 event |

### IRQARRAY19_EV_PENDING

*Address: 0xe000f000 + 0x10 = 0xe000f010*

*1* when a “nc_b19s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-44-ev-pending.png" alt="IRQARRAY19_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | MBOX_IRQ_AVAILABLE_DUPE | *1* when a “mbox_irq_available_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | MBOX_IRQ_ABORT_INIT_DUPE | *1* when a “mbox_irq_abort_init_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | MBOX_IRQ_DONE_DUPE | *1* when a “mbox_irq_done_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | MBOX_IRQ_ERROR_DUPE | *1* when a “mbox_irq_error_dupe” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B19S4 | *1* when a “nc_b19s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B19S5 | *1* when a “nc_b19s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B19S6 | *1* when a “nc_b19s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B19S7 | *1* when a “nc_b19s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B19S8 | *1* when a “nc_b19s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B19S9 | *1* when a “nc_b19s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B19S10 | *1* when a “nc_b19s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B19S11 | *1* when a “nc_b19s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B19S12 | *1* when a “nc_b19s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B19S13 | *1* when a “nc_b19s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B19S14 | *1* when a “nc_b19s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B19S15 | *1* when a “nc_b19s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY19_EV_ENABLE

*Address: 0xe000f000 + 0x14 = 0xe000f014*

*1* when a “nc_b19s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-45-ev-enable.png" alt="IRQARRAY19_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | MBOX_IRQ_AVAILABLE_DUPE | Write a 1 to enable the mbox_irq_available_dupe Event |
| \[1\] | MBOX_IRQ_ABORT_INIT_DUPE | Write a 1 to enable the mbox_irq_abort_init_dupe Event |
| \[2\] | MBOX_IRQ_DONE_DUPE | Write a 1 to enable the mbox_irq_done_dupe Event |
| \[3\] | MBOX_IRQ_ERROR_DUPE | Write a 1 to enable the mbox_irq_error_dupe Event |
| \[4\] | NC_B19S4 | Write a 1 to enable the nc_b19s4 Event |
| \[5\] | NC_B19S5 | Write a 1 to enable the nc_b19s5 Event |
| \[6\] | NC_B19S6 | Write a 1 to enable the nc_b19s6 Event |
| \[7\] | NC_B19S7 | Write a 1 to enable the nc_b19s7 Event |
| \[8\] | NC_B19S8 | Write a 1 to enable the nc_b19s8 Event |
| \[9\] | NC_B19S9 | Write a 1 to enable the nc_b19s9 Event |
| \[10\] | NC_B19S10 | Write a 1 to enable the nc_b19s10 Event |
| \[11\] | NC_B19S11 | Write a 1 to enable the nc_b19s11 Event |
| \[12\] | NC_B19S12 | Write a 1 to enable the nc_b19s12 Event |
| \[13\] | NC_B19S13 | Write a 1 to enable the nc_b19s13 Event |
| \[14\] | NC_B19S14 | Write a 1 to enable the nc_b19s14 Event |
| \[15\] | NC_B19S15 | Write a 1 to enable the nc_b19s15 Event |

## Register Listing for IRQARRAY2

| **Register** | **Address** |
|----|----|
| [IRQARRAY2_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-soft) | [0xe0010000](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-soft) |
| [IRQARRAY2_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-edge-triggered) | [0xe0010004](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-edge-triggered) |
| [IRQARRAY2_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-polarity) | [0xe0010008](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-polarity) |
| [IRQARRAY2_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-status) | [0xe001000c](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-status) |
| [IRQARRAY2_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-pending) | [0xe0010010](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-pending) |
| [IRQARRAY2_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-enable) | [0xe0010014](https://ci.betrusted.io/cramium-cpu/irqarray2.html#irqarray2-ev-enable) |

### IRQARRAY2_EV_SOFT

*Address: 0xe0010000 + 0x0 = 0xe0010000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY2_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY2_EV_EDGE_TRIGGERED

*Address: 0xe0010000 + 0x4 = 0xe0010004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY2_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY2_EV_POLARITY

*Address: 0xe0010000 + 0x8 = 0xe0010008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY2_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY2_EV_STATUS

*Address: 0xe0010000 + 0xc = 0xe001000c*

*1* when a “nc_b2s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-46-ev-status.png" alt="IRQARRAY2_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**            | **Description**                        |
|-----------|---------------------|----------------------------------------|
| \[0\]     | QFCIRQ              | Level of the qfcirq event              |
| \[1\]     | MDMAIRQ             | Level of the mdmairq event             |
| \[2\]     | MBOX_IRQ_AVAILABLE  | Level of the mbox_irq_available event  |
| \[3\]     | MBOX_IRQ_ABORT_INIT | Level of the mbox_irq_abort_init event |
| \[4\]     | MBOX_IRQ_DONE       | Level of the mbox_irq_done event       |
| \[5\]     | MBOX_IRQ_ERROR      | Level of the mbox_irq_error event      |
| \[6\]     | NC_B2S6             | Level of the nc_b2s6 event             |
| \[7\]     | NC_B2S7             | Level of the nc_b2s7 event             |
| \[8\]     | NC_B2S8             | Level of the nc_b2s8 event             |
| \[9\]     | NC_B2S9             | Level of the nc_b2s9 event             |
| \[10\]    | NC_B2S10            | Level of the nc_b2s10 event            |
| \[11\]    | NC_B2S11            | Level of the nc_b2s11 event            |
| \[12\]    | NC_B2S12            | Level of the nc_b2s12 event            |
| \[13\]    | NC_B2S13            | Level of the nc_b2s13 event            |
| \[14\]    | NC_B2S14            | Level of the nc_b2s14 event            |
| \[15\]    | NC_B2S15            | Level of the nc_b2s15 event            |

### IRQARRAY2_EV_PENDING

*Address: 0xe0010000 + 0x10 = 0xe0010010*

*1* when a “nc_b2s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-47-ev-pending.png" alt="IRQARRAY2_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | QFCIRQ | *1* when a “qfcirq” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | MDMAIRQ | *1* when a “mdmairq” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | MBOX_IRQ_AVAILABLE | *1* when a “mbox_irq_available” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | MBOX_IRQ_ABORT_INIT | *1* when a “mbox_irq_abort_init” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | MBOX_IRQ_DONE | *1* when a “mbox_irq_done” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | MBOX_IRQ_ERROR | *1* when a “mbox_irq_error” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B2S6 | *1* when a “nc_b2s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B2S7 | *1* when a “nc_b2s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B2S8 | *1* when a “nc_b2s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B2S9 | *1* when a “nc_b2s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B2S10 | *1* when a “nc_b2s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B2S11 | *1* when a “nc_b2s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B2S12 | *1* when a “nc_b2s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B2S13 | *1* when a “nc_b2s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B2S14 | *1* when a “nc_b2s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B2S15 | *1* when a “nc_b2s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY2_EV_ENABLE

*Address: 0xe0010000 + 0x14 = 0xe0010014*

*1* when a “nc_b2s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-48-ev-enable.png" alt="IRQARRAY2_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | QFCIRQ | Write a 1 to enable the qfcirq Event |
| \[1\] | MDMAIRQ | Write a 1 to enable the mdmairq Event |
| \[2\] | MBOX_IRQ_AVAILABLE | Write a 1 to enable the mbox_irq_available Event |
| \[3\] | MBOX_IRQ_ABORT_INIT | Write a 1 to enable the mbox_irq_abort_init Event |
| \[4\] | MBOX_IRQ_DONE | Write a 1 to enable the mbox_irq_done Event |
| \[5\] | MBOX_IRQ_ERROR | Write a 1 to enable the mbox_irq_error Event |
| \[6\] | NC_B2S6 | Write a 1 to enable the nc_b2s6 Event |
| \[7\] | NC_B2S7 | Write a 1 to enable the nc_b2s7 Event |
| \[8\] | NC_B2S8 | Write a 1 to enable the nc_b2s8 Event |
| \[9\] | NC_B2S9 | Write a 1 to enable the nc_b2s9 Event |
| \[10\] | NC_B2S10 | Write a 1 to enable the nc_b2s10 Event |
| \[11\] | NC_B2S11 | Write a 1 to enable the nc_b2s11 Event |
| \[12\] | NC_B2S12 | Write a 1 to enable the nc_b2s12 Event |
| \[13\] | NC_B2S13 | Write a 1 to enable the nc_b2s13 Event |
| \[14\] | NC_B2S14 | Write a 1 to enable the nc_b2s14 Event |
| \[15\] | NC_B2S15 | Write a 1 to enable the nc_b2s15 Event |

## Register Listing for IRQARRAY3

| **Register** | **Address** |
|----|----|
| [IRQARRAY3_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-soft) | [0xe0011000](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-soft) |
| [IRQARRAY3_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-edge-triggered) | [0xe0011004](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-edge-triggered) |
| [IRQARRAY3_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-polarity) | [0xe0011008](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-polarity) |
| [IRQARRAY3_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-status) | [0xe001100c](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-status) |
| [IRQARRAY3_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-pending) | [0xe0011010](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-pending) |
| [IRQARRAY3_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-enable) | [0xe0011014](https://ci.betrusted.io/cramium-cpu/irqarray3.html#irqarray3-ev-enable) |

### IRQARRAY3_EV_SOFT

*Address: 0xe0011000 + 0x0 = 0xe0011000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY3_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY3_EV_EDGE_TRIGGERED

*Address: 0xe0011000 + 0x4 = 0xe0011004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY3_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY3_EV_POLARITY

*Address: 0xe0011000 + 0x8 = 0xe0011008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY3_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY3_EV_STATUS

*Address: 0xe0011000 + 0xc = 0xe001100c*

*1* when a “nc_b3s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-49-ev-status.png" alt="IRQARRAY3_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**             |
|-----------|----------|-----------------------------|
| \[0\]     | SCEINTR0 | Level of the sceintr0 event |
| \[1\]     | SCEINTR1 | Level of the sceintr1 event |
| \[2\]     | SCEINTR2 | Level of the sceintr2 event |
| \[3\]     | SCEINTR3 | Level of the sceintr3 event |
| \[4\]     | SCEINTR4 | Level of the sceintr4 event |
| \[5\]     | SCEINTR5 | Level of the sceintr5 event |
| \[6\]     | SCEINTR6 | Level of the sceintr6 event |
| \[7\]     | SCEINTR7 | Level of the sceintr7 event |
| \[8\]     | NC_B3S8  | Level of the nc_b3s8 event  |
| \[9\]     | NC_B3S9  | Level of the nc_b3s9 event  |
| \[10\]    | NC_B3S10 | Level of the nc_b3s10 event |
| \[11\]    | NC_B3S11 | Level of the nc_b3s11 event |
| \[12\]    | NC_B3S12 | Level of the nc_b3s12 event |
| \[13\]    | NC_B3S13 | Level of the nc_b3s13 event |
| \[14\]    | NC_B3S14 | Level of the nc_b3s14 event |
| \[15\]    | NC_B3S15 | Level of the nc_b3s15 event |

### IRQARRAY3_EV_PENDING

*Address: 0xe0011000 + 0x10 = 0xe0011010*

*1* when a “nc_b3s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-50-ev-pending.png" alt="IRQARRAY3_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | SCEINTR0 | *1* when a “sceintr0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | SCEINTR1 | *1* when a “sceintr1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | SCEINTR2 | *1* when a “sceintr2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | SCEINTR3 | *1* when a “sceintr3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | SCEINTR4 | *1* when a “sceintr4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | SCEINTR5 | *1* when a “sceintr5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | SCEINTR6 | *1* when a “sceintr6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | SCEINTR7 | *1* when a “sceintr7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B3S8 | *1* when a “nc_b3s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B3S9 | *1* when a “nc_b3s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B3S10 | *1* when a “nc_b3s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B3S11 | *1* when a “nc_b3s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B3S12 | *1* when a “nc_b3s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B3S13 | *1* when a “nc_b3s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B3S14 | *1* when a “nc_b3s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B3S15 | *1* when a “nc_b3s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY3_EV_ENABLE

*Address: 0xe0011000 + 0x14 = 0xe0011014*

*1* when a “nc_b3s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-51-ev-enable.png" alt="IRQARRAY3_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description**                        |
|-----------|----------|----------------------------------------|
| \[0\]     | SCEINTR0 | Write a 1 to enable the sceintr0 Event |
| \[1\]     | SCEINTR1 | Write a 1 to enable the sceintr1 Event |
| \[2\]     | SCEINTR2 | Write a 1 to enable the sceintr2 Event |
| \[3\]     | SCEINTR3 | Write a 1 to enable the sceintr3 Event |
| \[4\]     | SCEINTR4 | Write a 1 to enable the sceintr4 Event |
| \[5\]     | SCEINTR5 | Write a 1 to enable the sceintr5 Event |
| \[6\]     | SCEINTR6 | Write a 1 to enable the sceintr6 Event |
| \[7\]     | SCEINTR7 | Write a 1 to enable the sceintr7 Event |
| \[8\]     | NC_B3S8  | Write a 1 to enable the nc_b3s8 Event  |
| \[9\]     | NC_B3S9  | Write a 1 to enable the nc_b3s9 Event  |
| \[10\]    | NC_B3S10 | Write a 1 to enable the nc_b3s10 Event |
| \[11\]    | NC_B3S11 | Write a 1 to enable the nc_b3s11 Event |
| \[12\]    | NC_B3S12 | Write a 1 to enable the nc_b3s12 Event |
| \[13\]    | NC_B3S13 | Write a 1 to enable the nc_b3s13 Event |
| \[14\]    | NC_B3S14 | Write a 1 to enable the nc_b3s14 Event |
| \[15\]    | NC_B3S15 | Write a 1 to enable the nc_b3s15 Event |

## Register Listing for IRQARRAY4

| **Register** | **Address** |
|----|----|
| [IRQARRAY4_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-soft) | [0xe0012000](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-soft) |
| [IRQARRAY4_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-edge-triggered) | [0xe0012004](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-edge-triggered) |
| [IRQARRAY4_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-polarity) | [0xe0012008](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-polarity) |
| [IRQARRAY4_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-status) | [0xe001200c](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-status) |
| [IRQARRAY4_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-pending) | [0xe0012010](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-pending) |
| [IRQARRAY4_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-enable) | [0xe0012014](https://ci.betrusted.io/cramium-cpu/irqarray4.html#irqarray4-ev-enable) |

### IRQARRAY4_EV_SOFT

*Address: 0xe0012000 + 0x0 = 0xe0012000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY4_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY4_EV_EDGE_TRIGGERED

*Address: 0xe0012000 + 0x4 = 0xe0012004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY4_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY4_EV_POLARITY

*Address: 0xe0012000 + 0x8 = 0xe0012008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY4_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY4_EV_STATUS

*Address: 0xe0012000 + 0xc = 0xe001200c*

*1* when a “nc_b4s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-52-ev-status.png" alt="IRQARRAY4_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**             |
|-----------|----------|-----------------------------|
| \[0\]     | NC_B4S0  | Level of the nc_b4s0 event  |
| \[1\]     | NC_B4S1  | Level of the nc_b4s1 event  |
| \[2\]     | NC_B4S2  | Level of the nc_b4s2 event  |
| \[3\]     | NC_B4S3  | Level of the nc_b4s3 event  |
| \[4\]     | NC_B4S4  | Level of the nc_b4s4 event  |
| \[5\]     | NC_B4S5  | Level of the nc_b4s5 event  |
| \[6\]     | NC_B4S6  | Level of the nc_b4s6 event  |
| \[7\]     | NC_B4S7  | Level of the nc_b4s7 event  |
| \[8\]     | NC_B4S8  | Level of the nc_b4s8 event  |
| \[9\]     | NC_B4S9  | Level of the nc_b4s9 event  |
| \[10\]    | NC_B4S10 | Level of the nc_b4s10 event |
| \[11\]    | NC_B4S11 | Level of the nc_b4s11 event |
| \[12\]    | NC_B4S12 | Level of the nc_b4s12 event |
| \[13\]    | NC_B4S13 | Level of the nc_b4s13 event |
| \[14\]    | NC_B4S14 | Level of the nc_b4s14 event |
| \[15\]    | NC_B4S15 | Level of the nc_b4s15 event |

### IRQARRAY4_EV_PENDING

*Address: 0xe0012000 + 0x10 = 0xe0012010*

*1* when a “nc_b4s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-53-ev-pending.png" alt="IRQARRAY4_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | NC_B4S0 | *1* when a “nc_b4s0” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | NC_B4S1 | *1* when a “nc_b4s1” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | NC_B4S2 | *1* when a “nc_b4s2” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | NC_B4S3 | *1* when a “nc_b4s3” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | NC_B4S4 | *1* when a “nc_b4s4” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | NC_B4S5 | *1* when a “nc_b4s5” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B4S6 | *1* when a “nc_b4s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B4S7 | *1* when a “nc_b4s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | NC_B4S8 | *1* when a “nc_b4s8” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | NC_B4S9 | *1* when a “nc_b4s9” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B4S10 | *1* when a “nc_b4s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B4S11 | *1* when a “nc_b4s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | NC_B4S12 | *1* when a “nc_b4s12” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | NC_B4S13 | *1* when a “nc_b4s13” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B4S14 | *1* when a “nc_b4s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B4S15 | *1* when a “nc_b4s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY4_EV_ENABLE

*Address: 0xe0012000 + 0x14 = 0xe0012014*

*1* when a “nc_b4s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-54-ev-enable.png" alt="IRQARRAY4_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description**                        |
|-----------|----------|----------------------------------------|
| \[0\]     | NC_B4S0  | Write a 1 to enable the nc_b4s0 Event  |
| \[1\]     | NC_B4S1  | Write a 1 to enable the nc_b4s1 Event  |
| \[2\]     | NC_B4S2  | Write a 1 to enable the nc_b4s2 Event  |
| \[3\]     | NC_B4S3  | Write a 1 to enable the nc_b4s3 Event  |
| \[4\]     | NC_B4S4  | Write a 1 to enable the nc_b4s4 Event  |
| \[5\]     | NC_B4S5  | Write a 1 to enable the nc_b4s5 Event  |
| \[6\]     | NC_B4S6  | Write a 1 to enable the nc_b4s6 Event  |
| \[7\]     | NC_B4S7  | Write a 1 to enable the nc_b4s7 Event  |
| \[8\]     | NC_B4S8  | Write a 1 to enable the nc_b4s8 Event  |
| \[9\]     | NC_B4S9  | Write a 1 to enable the nc_b4s9 Event  |
| \[10\]    | NC_B4S10 | Write a 1 to enable the nc_b4s10 Event |
| \[11\]    | NC_B4S11 | Write a 1 to enable the nc_b4s11 Event |
| \[12\]    | NC_B4S12 | Write a 1 to enable the nc_b4s12 Event |
| \[13\]    | NC_B4S13 | Write a 1 to enable the nc_b4s13 Event |
| \[14\]    | NC_B4S14 | Write a 1 to enable the nc_b4s14 Event |
| \[15\]    | NC_B4S15 | Write a 1 to enable the nc_b4s15 Event |

## Register Listing for IRQARRAY5

| **Register** | **Address** |
|----|----|
| [IRQARRAY5_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-soft) | [0xe0013000](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-soft) |
| [IRQARRAY5_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-edge-triggered) | [0xe0013004](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-edge-triggered) |
| [IRQARRAY5_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-polarity) | [0xe0013008](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-polarity) |
| [IRQARRAY5_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-status) | [0xe001300c](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-status) |
| [IRQARRAY5_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-pending) | [0xe0013010](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-pending) |
| [IRQARRAY5_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-enable) | [0xe0013014](https://ci.betrusted.io/cramium-cpu/irqarray5.html#irqarray5-ev-enable) |

### IRQARRAY5_EV_SOFT

*Address: 0xe0013000 + 0x0 = 0xe0013000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY5_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY5_EV_EDGE_TRIGGERED

*Address: 0xe0013000 + 0x4 = 0xe0013004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY5_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY5_EV_POLARITY

*Address: 0xe0013000 + 0x8 = 0xe0013008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY5_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY5_EV_STATUS

*Address: 0xe0013000 + 0xc = 0xe001300c*

*1* when a “uart3_err” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-55-ev-status.png" alt="IRQARRAY5_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**      | **Description**                  |
|-----------|---------------|----------------------------------|
| \[0\]     | UART0_RX      | Level of the uart0_rx event      |
| \[1\]     | UART0_TX      | Level of the uart0_tx event      |
| \[2\]     | UART0_RX_CHAR | Level of the uart0_rx_char event |
| \[3\]     | UART0_ERR     | Level of the uart0_err event     |
| \[4\]     | UART1_RX      | Level of the uart1_rx event      |
| \[5\]     | UART1_TX      | Level of the uart1_tx event      |
| \[6\]     | UART1_RX_CHAR | Level of the uart1_rx_char event |
| \[7\]     | UART1_ERR     | Level of the uart1_err event     |
| \[8\]     | UART2_RX      | Level of the uart2_rx event      |
| \[9\]     | UART2_TX      | Level of the uart2_tx event      |
| \[10\]    | UART2_RX_CHAR | Level of the uart2_rx_char event |
| \[11\]    | UART2_ERR     | Level of the uart2_err event     |
| \[12\]    | UART3_RX      | Level of the uart3_rx event      |
| \[13\]    | UART3_TX      | Level of the uart3_tx event      |
| \[14\]    | UART3_RX_CHAR | Level of the uart3_rx_char event |
| \[15\]    | UART3_ERR     | Level of the uart3_err event     |

### IRQARRAY5_EV_PENDING

*Address: 0xe0013000 + 0x10 = 0xe0013010*

*1* when a “uart3_err” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-56-ev-pending.png" alt="IRQARRAY5_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | UART0_RX | *1* when a “uart0_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | UART0_TX | *1* when a “uart0_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | UART0_RX_CHAR | *1* when a “uart0_rx_char” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | UART0_ERR | *1* when a “uart0_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | UART1_RX | *1* when a “uart1_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | UART1_TX | *1* when a “uart1_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | UART1_RX_CHAR | *1* when a “uart1_rx_char” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | UART1_ERR | *1* when a “uart1_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | UART2_RX | *1* when a “uart2_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | UART2_TX | *1* when a “uart2_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | UART2_RX_CHAR | *1* when a “uart2_rx_char” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | UART2_ERR | *1* when a “uart2_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | UART3_RX | *1* when a “uart3_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | UART3_TX | *1* when a “uart3_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | UART3_RX_CHAR | *1* when a “uart3_rx_char” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | UART3_ERR | *1* when a “uart3_err” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY5_EV_ENABLE

*Address: 0xe0013000 + 0x14 = 0xe0013014*

*1* when a “uart3_err” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-57-ev-enable.png" alt="IRQARRAY5_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**      | **Description**                             |
|-----------|---------------|---------------------------------------------|
| \[0\]     | UART0_RX      | Write a 1 to enable the uart0_rx Event      |
| \[1\]     | UART0_TX      | Write a 1 to enable the uart0_tx Event      |
| \[2\]     | UART0_RX_CHAR | Write a 1 to enable the uart0_rx_char Event |
| \[3\]     | UART0_ERR     | Write a 1 to enable the uart0_err Event     |
| \[4\]     | UART1_RX      | Write a 1 to enable the uart1_rx Event      |
| \[5\]     | UART1_TX      | Write a 1 to enable the uart1_tx Event      |
| \[6\]     | UART1_RX_CHAR | Write a 1 to enable the uart1_rx_char Event |
| \[7\]     | UART1_ERR     | Write a 1 to enable the uart1_err Event     |
| \[8\]     | UART2_RX      | Write a 1 to enable the uart2_rx Event      |
| \[9\]     | UART2_TX      | Write a 1 to enable the uart2_tx Event      |
| \[10\]    | UART2_RX_CHAR | Write a 1 to enable the uart2_rx_char Event |
| \[11\]    | UART2_ERR     | Write a 1 to enable the uart2_err Event     |
| \[12\]    | UART3_RX      | Write a 1 to enable the uart3_rx Event      |
| \[13\]    | UART3_TX      | Write a 1 to enable the uart3_tx Event      |
| \[14\]    | UART3_RX_CHAR | Write a 1 to enable the uart3_rx_char Event |
| \[15\]    | UART3_ERR     | Write a 1 to enable the uart3_err Event     |

## Register Listing for IRQARRAY6

| **Register** | **Address** |
|----|----|
| [IRQARRAY6_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-soft) | [0xe0014000](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-soft) |
| [IRQARRAY6_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-edge-triggered) | [0xe0014004](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-edge-triggered) |
| [IRQARRAY6_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-polarity) | [0xe0014008](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-polarity) |
| [IRQARRAY6_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-status) | [0xe001400c](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-status) |
| [IRQARRAY6_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-pending) | [0xe0014010](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-pending) |
| [IRQARRAY6_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-enable) | [0xe0014014](https://ci.betrusted.io/cramium-cpu/irqarray6.html#irqarray6-ev-enable) |

### IRQARRAY6_EV_SOFT

*Address: 0xe0014000 + 0x0 = 0xe0014000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY6_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY6_EV_EDGE_TRIGGERED

*Address: 0xe0014000 + 0x4 = 0xe0014004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY6_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY6_EV_POLARITY

*Address: 0xe0014000 + 0x8 = 0xe0014008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY6_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY6_EV_STATUS

*Address: 0xe0014000 + 0xc = 0xe001400c*

*1* when a “spim3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-58-ev-status.png" alt="IRQARRAY6_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**  | **Description**              |
|-----------|-----------|------------------------------|
| \[0\]     | SPIM0_RX  | Level of the spim0_rx event  |
| \[1\]     | SPIM0_TX  | Level of the spim0_tx event  |
| \[2\]     | SPIM0_CMD | Level of the spim0_cmd event |
| \[3\]     | SPIM0_EOT | Level of the spim0_eot event |
| \[4\]     | SPIM1_RX  | Level of the spim1_rx event  |
| \[5\]     | SPIM1_TX  | Level of the spim1_tx event  |
| \[6\]     | SPIM1_CMD | Level of the spim1_cmd event |
| \[7\]     | SPIM1_EOT | Level of the spim1_eot event |
| \[8\]     | SPIM2_RX  | Level of the spim2_rx event  |
| \[9\]     | SPIM2_TX  | Level of the spim2_tx event  |
| \[10\]    | SPIM2_CMD | Level of the spim2_cmd event |
| \[11\]    | SPIM2_EOT | Level of the spim2_eot event |
| \[12\]    | SPIM3_RX  | Level of the spim3_rx event  |
| \[13\]    | SPIM3_TX  | Level of the spim3_tx event  |
| \[14\]    | SPIM3_CMD | Level of the spim3_cmd event |
| \[15\]    | SPIM3_EOT | Level of the spim3_eot event |

### IRQARRAY6_EV_PENDING

*Address: 0xe0014000 + 0x10 = 0xe0014010*

*1* when a “spim3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-59-ev-pending.png" alt="IRQARRAY6_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | SPIM0_RX | *1* when a “spim0_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | SPIM0_TX | *1* when a “spim0_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | SPIM0_CMD | *1* when a “spim0_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | SPIM0_EOT | *1* when a “spim0_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | SPIM1_RX | *1* when a “spim1_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | SPIM1_TX | *1* when a “spim1_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | SPIM1_CMD | *1* when a “spim1_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | SPIM1_EOT | *1* when a “spim1_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | SPIM2_RX | *1* when a “spim2_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | SPIM2_TX | *1* when a “spim2_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | SPIM2_CMD | *1* when a “spim2_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | SPIM2_EOT | *1* when a “spim2_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | SPIM3_RX | *1* when a “spim3_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | SPIM3_TX | *1* when a “spim3_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | SPIM3_CMD | *1* when a “spim3_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | SPIM3_EOT | *1* when a “spim3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY6_EV_ENABLE

*Address: 0xe0014000 + 0x14 = 0xe0014014*

*1* when a “spim3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-60-ev-enable.png" alt="IRQARRAY6_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**  | **Description**                         |
|-----------|-----------|-----------------------------------------|
| \[0\]     | SPIM0_RX  | Write a 1 to enable the spim0_rx Event  |
| \[1\]     | SPIM0_TX  | Write a 1 to enable the spim0_tx Event  |
| \[2\]     | SPIM0_CMD | Write a 1 to enable the spim0_cmd Event |
| \[3\]     | SPIM0_EOT | Write a 1 to enable the spim0_eot Event |
| \[4\]     | SPIM1_RX  | Write a 1 to enable the spim1_rx Event  |
| \[5\]     | SPIM1_TX  | Write a 1 to enable the spim1_tx Event  |
| \[6\]     | SPIM1_CMD | Write a 1 to enable the spim1_cmd Event |
| \[7\]     | SPIM1_EOT | Write a 1 to enable the spim1_eot Event |
| \[8\]     | SPIM2_RX  | Write a 1 to enable the spim2_rx Event  |
| \[9\]     | SPIM2_TX  | Write a 1 to enable the spim2_tx Event  |
| \[10\]    | SPIM2_CMD | Write a 1 to enable the spim2_cmd Event |
| \[11\]    | SPIM2_EOT | Write a 1 to enable the spim2_eot Event |
| \[12\]    | SPIM3_RX  | Write a 1 to enable the spim3_rx Event  |
| \[13\]    | SPIM3_TX  | Write a 1 to enable the spim3_tx Event  |
| \[14\]    | SPIM3_CMD | Write a 1 to enable the spim3_cmd Event |
| \[15\]    | SPIM3_EOT | Write a 1 to enable the spim3_eot Event |

## Register Listing for IRQARRAY7

| **Register** | **Address** |
|----|----|
| [IRQARRAY7_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-soft) | [0xe0015000](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-soft) |
| [IRQARRAY7_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-edge-triggered) | [0xe0015004](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-edge-triggered) |
| [IRQARRAY7_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-polarity) | [0xe0015008](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-polarity) |
| [IRQARRAY7_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-status) | [0xe001500c](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-status) |
| [IRQARRAY7_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-pending) | [0xe0015010](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-pending) |
| [IRQARRAY7_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-enable) | [0xe0015014](https://ci.betrusted.io/cramium-cpu/irqarray7.html#irqarray7-ev-enable) |

### IRQARRAY7_EV_SOFT

*Address: 0xe0015000 + 0x0 = 0xe0015000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY7_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY7_EV_EDGE_TRIGGERED

*Address: 0xe0015000 + 0x4 = 0xe0015004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY7_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY7_EV_POLARITY

*Address: 0xe0015000 + 0x8 = 0xe0015008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY7_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY7_EV_STATUS

*Address: 0xe0015000 + 0xc = 0xe001500c*

*1* when a “i2c3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-61-ev-status.png" alt="IRQARRAY7_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**             |
|-----------|----------|-----------------------------|
| \[0\]     | I2C0_RX  | Level of the i2c0_rx event  |
| \[1\]     | I2C0_TX  | Level of the i2c0_tx event  |
| \[2\]     | I2C0_CMD | Level of the i2c0_cmd event |
| \[3\]     | I2C0_EOT | Level of the i2c0_eot event |
| \[4\]     | I2C1_RX  | Level of the i2c1_rx event  |
| \[5\]     | I2C1_TX  | Level of the i2c1_tx event  |
| \[6\]     | I2C1_CMD | Level of the i2c1_cmd event |
| \[7\]     | I2C1_EOT | Level of the i2c1_eot event |
| \[8\]     | I2C2_RX  | Level of the i2c2_rx event  |
| \[9\]     | I2C2_TX  | Level of the i2c2_tx event  |
| \[10\]    | I2C2_CMD | Level of the i2c2_cmd event |
| \[11\]    | I2C2_EOT | Level of the i2c2_eot event |
| \[12\]    | I2C3_RX  | Level of the i2c3_rx event  |
| \[13\]    | I2C3_TX  | Level of the i2c3_tx event  |
| \[14\]    | I2C3_CMD | Level of the i2c3_cmd event |
| \[15\]    | I2C3_EOT | Level of the i2c3_eot event |

### IRQARRAY7_EV_PENDING

*Address: 0xe0015000 + 0x10 = 0xe0015010*

*1* when a “i2c3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-62-ev-pending.png" alt="IRQARRAY7_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | I2C0_RX | *1* when a “i2c0_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | I2C0_TX | *1* when a “i2c0_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | I2C0_CMD | *1* when a “i2c0_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | I2C0_EOT | *1* when a “i2c0_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | I2C1_RX | *1* when a “i2c1_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | I2C1_TX | *1* when a “i2c1_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | I2C1_CMD | *1* when a “i2c1_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | I2C1_EOT | *1* when a “i2c1_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | I2C2_RX | *1* when a “i2c2_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | I2C2_TX | *1* when a “i2c2_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | I2C2_CMD | *1* when a “i2c2_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | I2C2_EOT | *1* when a “i2c2_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | I2C3_RX | *1* when a “i2c3_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | I2C3_TX | *1* when a “i2c3_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | I2C3_CMD | *1* when a “i2c3_cmd” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | I2C3_EOT | *1* when a “i2c3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY7_EV_ENABLE

*Address: 0xe0015000 + 0x14 = 0xe0015014*

*1* when a “i2c3_eot” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-63-ev-enable.png" alt="IRQARRAY7_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description**                        |
|-----------|----------|----------------------------------------|
| \[0\]     | I2C0_RX  | Write a 1 to enable the i2c0_rx Event  |
| \[1\]     | I2C0_TX  | Write a 1 to enable the i2c0_tx Event  |
| \[2\]     | I2C0_CMD | Write a 1 to enable the i2c0_cmd Event |
| \[3\]     | I2C0_EOT | Write a 1 to enable the i2c0_eot Event |
| \[4\]     | I2C1_RX  | Write a 1 to enable the i2c1_rx Event  |
| \[5\]     | I2C1_TX  | Write a 1 to enable the i2c1_tx Event  |
| \[6\]     | I2C1_CMD | Write a 1 to enable the i2c1_cmd Event |
| \[7\]     | I2C1_EOT | Write a 1 to enable the i2c1_eot Event |
| \[8\]     | I2C2_RX  | Write a 1 to enable the i2c2_rx Event  |
| \[9\]     | I2C2_TX  | Write a 1 to enable the i2c2_tx Event  |
| \[10\]    | I2C2_CMD | Write a 1 to enable the i2c2_cmd Event |
| \[11\]    | I2C2_EOT | Write a 1 to enable the i2c2_eot Event |
| \[12\]    | I2C3_RX  | Write a 1 to enable the i2c3_rx Event  |
| \[13\]    | I2C3_TX  | Write a 1 to enable the i2c3_tx Event  |
| \[14\]    | I2C3_CMD | Write a 1 to enable the i2c3_cmd Event |
| \[15\]    | I2C3_EOT | Write a 1 to enable the i2c3_eot Event |

## Register Listing for IRQARRAY8

| **Register** | **Address** |
|----|----|
| [IRQARRAY8_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-soft) | [0xe0016000](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-soft) |
| [IRQARRAY8_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-edge-triggered) | [0xe0016004](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-edge-triggered) |
| [IRQARRAY8_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-polarity) | [0xe0016008](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-polarity) |
| [IRQARRAY8_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-status) | [0xe001600c](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-status) |
| [IRQARRAY8_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-pending) | [0xe0016010](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-pending) |
| [IRQARRAY8_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-enable) | [0xe0016014](https://ci.betrusted.io/cramium-cpu/irqarray8.html#irqarray8-ev-enable) |

### IRQARRAY8_EV_SOFT

*Address: 0xe0016000 + 0x0 = 0xe0016000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY8_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY8_EV_EDGE_TRIGGERED

*Address: 0xe0016000 + 0x4 = 0xe0016004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY8_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY8_EV_POLARITY

*Address: 0xe0016000 + 0x8 = 0xe0016008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY8_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY8_EV_STATUS

*Address: 0xe0016000 + 0xc = 0xe001600c*

*1* when a “nc_b8s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-64-ev-status.png" alt="IRQARRAY8_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**   | **Description**               |
|-----------|------------|-------------------------------|
| \[0\]     | SDIO_RX    | Level of the sdio_rx event    |
| \[1\]     | SDIO_TX    | Level of the sdio_tx event    |
| \[2\]     | SDIO_EOT   | Level of the sdio_eot event   |
| \[3\]     | SDIO_ERR   | Level of the sdio_err event   |
| \[4\]     | I2S_RX     | Level of the i2s_rx event     |
| \[5\]     | I2S_TX     | Level of the i2s_tx event     |
| \[6\]     | NC_B8S6    | Level of the nc_b8s6 event    |
| \[7\]     | NC_B8S7    | Level of the nc_b8s7 event    |
| \[8\]     | CAM_RX     | Level of the cam_rx event     |
| \[9\]     | ADC_RX     | Level of the adc_rx event     |
| \[10\]    | NC_B8S10   | Level of the nc_b8s10 event   |
| \[11\]    | NC_B8S11   | Level of the nc_b8s11 event   |
| \[12\]    | FILTER_EOT | Level of the filter_eot event |
| \[13\]    | FILTER_ACT | Level of the filter_act event |
| \[14\]    | NC_B8S14   | Level of the nc_b8s14 event   |
| \[15\]    | NC_B8S15   | Level of the nc_b8s15 event   |

### IRQARRAY8_EV_PENDING

*Address: 0xe0016000 + 0x10 = 0xe0016010*

*1* when a “nc_b8s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-65-ev-pending.png" alt="IRQARRAY8_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | SDIO_RX | *1* when a “sdio_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | SDIO_TX | *1* when a “sdio_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | SDIO_EOT | *1* when a “sdio_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | SDIO_ERR | *1* when a “sdio_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | I2S_RX | *1* when a “i2s_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | I2S_TX | *1* when a “i2s_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | NC_B8S6 | *1* when a “nc_b8s6” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B8S7 | *1* when a “nc_b8s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | CAM_RX | *1* when a “cam_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | ADC_RX | *1* when a “adc_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | NC_B8S10 | *1* when a “nc_b8s10” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B8S11 | *1* when a “nc_b8s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | FILTER_EOT | *1* when a “filter_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | FILTER_ACT | *1* when a “filter_act” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | NC_B8S14 | *1* when a “nc_b8s14” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | NC_B8S15 | *1* when a “nc_b8s15” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY8_EV_ENABLE

*Address: 0xe0016000 + 0x14 = 0xe0016014*

*1* when a “nc_b8s15” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-66-ev-enable.png" alt="IRQARRAY8_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**   | **Description**                          |
|-----------|------------|------------------------------------------|
| \[0\]     | SDIO_RX    | Write a 1 to enable the sdio_rx Event    |
| \[1\]     | SDIO_TX    | Write a 1 to enable the sdio_tx Event    |
| \[2\]     | SDIO_EOT   | Write a 1 to enable the sdio_eot Event   |
| \[3\]     | SDIO_ERR   | Write a 1 to enable the sdio_err Event   |
| \[4\]     | I2S_RX     | Write a 1 to enable the i2s_rx Event     |
| \[5\]     | I2S_TX     | Write a 1 to enable the i2s_tx Event     |
| \[6\]     | NC_B8S6    | Write a 1 to enable the nc_b8s6 Event    |
| \[7\]     | NC_B8S7    | Write a 1 to enable the nc_b8s7 Event    |
| \[8\]     | CAM_RX     | Write a 1 to enable the cam_rx Event     |
| \[9\]     | ADC_RX     | Write a 1 to enable the adc_rx Event     |
| \[10\]    | NC_B8S10   | Write a 1 to enable the nc_b8s10 Event   |
| \[11\]    | NC_B8S11   | Write a 1 to enable the nc_b8s11 Event   |
| \[12\]    | FILTER_EOT | Write a 1 to enable the filter_eot Event |
| \[13\]    | FILTER_ACT | Write a 1 to enable the filter_act Event |
| \[14\]    | NC_B8S14   | Write a 1 to enable the nc_b8s14 Event   |
| \[15\]    | NC_B8S15   | Write a 1 to enable the nc_b8s15 Event   |

## Register Listing for IRQARRAY9

| **Register** | **Address** |
|----|----|
| [IRQARRAY9_EV_SOFT](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-soft) | [0xe0017000](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-soft) |
| [IRQARRAY9_EV_EDGE_TRIGGERED](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-edge-triggered) | [0xe0017004](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-edge-triggered) |
| [IRQARRAY9_EV_POLARITY](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-polarity) | [0xe0017008](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-polarity) |
| [IRQARRAY9_EV_STATUS](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-status) | [0xe001700c](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-status) |
| [IRQARRAY9_EV_PENDING](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-pending) | [0xe0017010](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-pending) |
| [IRQARRAY9_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-enable) | [0xe0017014](https://ci.betrusted.io/cramium-cpu/irqarray9.html#irqarray9-ev-enable) |

### IRQARRAY9_EV_SOFT

*Address: 0xe0017000 + 0x0 = 0xe0017000*

Software interrupt trigger register.

Bits set to *1* will trigger an interrupt. Interrupts trigger on write, but the value will persist in the register, allowing software to determine if a software interrupt was triggered by reading back the register.

Software is responsible for clearing the register to 0.

Repeated *1* writes without clearing will still trigger an interrupt.

<img src="images/irqarray-image-13-ev-soft.png" alt="IRQARRAY9_EV_SOFT register layout" class="register-layout">

| **Field** | **Name** | **Description**                                |
|-----------|----------|------------------------------------------------|
| \[15:0\]  | TRIGGER  | Writing a 1 to this bit triggers the function. |

### IRQARRAY9_EV_EDGE_TRIGGERED

*Address: 0xe0017000 + 0x4 = 0xe0017004*

If a bit is set to 1, then the hardware trigger is edge-triggered

<img src="images/irqarray-image-14-ev-edge-triggered.png" alt="IRQARRAY9_EV_EDGE_TRIGGERED register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY9_EV_POLARITY

*Address: 0xe0017000 + 0x8 = 0xe0017008*

If a bit is set to 1, then the polarity is rising edge triggered; 0 is falling edge triggered. Bit is ignored if *edge_triggered* is 0.

<img src="images/irqarray-image-15-ev-polarity.png" alt="IRQARRAY9_EV_POLARITY register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|-----------|----------|-----------------|
|           |          |                 |

### IRQARRAY9_EV_STATUS

*Address: 0xe0017000 + 0xc = 0xe001700c*

*1* when a “pwm3_ev” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-67-ev-status.png" alt="IRQARRAY9_EV_STATUS register layout" class="register-layout">

| **Field** | **Name**     | **Description**                 |
|-----------|--------------|---------------------------------|
| \[0\]     | SCIF_RX      | Level of the scif_rx event      |
| \[1\]     | SCIF_TX      | Level of the scif_tx event      |
| \[2\]     | SCIF_RX_CHAR | Level of the scif_rx_char event |
| \[3\]     | SCIF_ERR     | Level of the scif_err event     |
| \[4\]     | SPIS0_RX     | Level of the spis0_rx event     |
| \[5\]     | SPIS0_TX     | Level of the spis0_tx event     |
| \[6\]     | SPIS0_EOT    | Level of the spis0_eot event    |
| \[7\]     | NC_B9S7      | Level of the nc_b9s7 event      |
| \[8\]     | SPIS1_RX     | Level of the spis1_rx event     |
| \[9\]     | SPIS1_TX     | Level of the spis1_tx event     |
| \[10\]    | SPIS1_EOT    | Level of the spis1_eot event    |
| \[11\]    | NC_B9S11     | Level of the nc_b9s11 event     |
| \[12\]    | PWM0_EV      | Level of the pwm0_ev event      |
| \[13\]    | PWM1_EV      | Level of the pwm1_ev event      |
| \[14\]    | PWM2_EV      | Level of the pwm2_ev event      |
| \[15\]    | PWM3_EV      | Level of the pwm3_ev event      |

### IRQARRAY9_EV_PENDING

*Address: 0xe0017000 + 0x10 = 0xe0017010*

*1* when a “pwm3_ev” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-68-ev-pending.png" alt="IRQARRAY9_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | SCIF_RX | *1* when a “scif_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[1\] | SCIF_TX | *1* when a “scif_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[2\] | SCIF_RX_CHAR | *1* when a “scif_rx_char” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[3\] | SCIF_ERR | *1* when a “scif_err” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[4\] | SPIS0_RX | *1* when a “spis0_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[5\] | SPIS0_TX | *1* when a “spis0_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[6\] | SPIS0_EOT | *1* when a “spis0_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[7\] | NC_B9S7 | *1* when a “nc_b9s7” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[8\] | SPIS1_RX | *1* when a “spis1_rx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[9\] | SPIS1_TX | *1* when a “spis1_tx” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[10\] | SPIS1_EOT | *1* when a “spis1_eot” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[11\] | NC_B9S11 | *1* when a “nc_b9s11” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[12\] | PWM0_EV | *1* when a “pwm0_ev” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[13\] | PWM1_EV | *1* when a “pwm1_ev” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[14\] | PWM2_EV | *1* when a “pwm2_ev” event occurs. This event uses an *EventSourceFlex* form of triggering |
| \[15\] | PWM3_EV | *1* when a “pwm3_ev” event occurs. This event uses an *EventSourceFlex* form of triggering |

### IRQARRAY9_EV_ENABLE

*Address: 0xe0017000 + 0x14 = 0xe0017014*

*1* when a “pwm3_ev” event occurs. This event uses an *EventSourceFlex* form of triggering

<img src="images/irqarray-image-69-ev-enable.png" alt="IRQARRAY9_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name**     | **Description**                            |
|-----------|--------------|--------------------------------------------|
| \[0\]     | SCIF_RX      | Write a 1 to enable the scif_rx Event      |
| \[1\]     | SCIF_TX      | Write a 1 to enable the scif_tx Event      |
| \[2\]     | SCIF_RX_CHAR | Write a 1 to enable the scif_rx_char Event |
| \[3\]     | SCIF_ERR     | Write a 1 to enable the scif_err Event     |
| \[4\]     | SPIS0_RX     | Write a 1 to enable the spis0_rx Event     |
| \[5\]     | SPIS0_TX     | Write a 1 to enable the spis0_tx Event     |
| \[6\]     | SPIS0_EOT    | Write a 1 to enable the spis0_eot Event    |
| \[7\]     | NC_B9S7      | Write a 1 to enable the nc_b9s7 Event      |
| \[8\]     | SPIS1_RX     | Write a 1 to enable the spis1_rx Event     |
| \[9\]     | SPIS1_TX     | Write a 1 to enable the spis1_tx Event     |
| \[10\]    | SPIS1_EOT    | Write a 1 to enable the spis1_eot Event    |
| \[11\]    | NC_B9S11     | Write a 1 to enable the nc_b9s11 Event     |
| \[12\]    | PWM0_EV      | Write a 1 to enable the pwm0_ev Event      |
| \[13\]    | PWM1_EV      | Write a 1 to enable the pwm1_ev Event      |
| \[14\]    | PWM2_EV      | Write a 1 to enable the pwm2_ev Event      |
| \[15\]    | PWM3_EV      | Write a 1 to enable the pwm3_ev Event      |
