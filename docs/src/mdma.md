# Direct Memory Access (MDMA)

## MDMA Introduction

![MDMA block diagram](images/mdma-block-diagram.png)

The controller contains the following main functional blocks:

- *APB block*
- *AHB block*
- *DMA control block*
- **APB block**

The APB block contains the registers that enable you to configure the controller by using the APB slave interface. It has 4KB of memory allocated to it and *Programmer’s Model* and *Programmer’s Model for Test* describe the registers.

- **AHB block**

The controller contains a single AHB-Lite master that enables it to transfer data from a source AHB slave to a destination AHB slave using a 32-bit data bus. The controller is compliant to the AMBA 3 AHB-Lite protocol.

- **DMA control block**

This block contains the control logic that provides the following features:

- arbitrates the incoming requests.
- indicates which channel is active.
- indicates when a channel is complete.
- indicates when an ERROR has occurred on the AHB-Lite interface.
- enables slow peripherals to stall the completion of a DMA cycle.
- waits for a request to clear before completing a DMA cycle.
- performs multiple or single DMA transfers for each request.
- perform the following types of DMA transfers:
  - sram-to-sram
  - ifram-to-ifram
  - sram-to-ifram
  - sram-to-xipflash
  - ifram-to-xipflash

## MDMA Main Features

- It is compatible with AHB-Lite for the DMA transfers.
- It is compatible with APB for programming the registers.
- It has a single AHB-Lite master for transferring data using a 32-bit address bus and 32-bit data bus.
- It has a configurable number of DMA channels.
- Each DMA channel has dedicated handshake signals.
- Each DMA channel has a programmable priority level.
- Each priority level arbitrates using a fixed priority that is determined by the DMA channel number.
- It supports multiple transfer types:
  - memory-to-memory
- It supports multiple DMA cycle types.
- It supports multiple DMA transfer data widths.
- Each DMA channel can access a primary, and alternate, channel control data structure.
- All the channel control data is stored in system memory in little-endian format
- It performs all DMA transfers using the SINGLE AHB-Lite burst type.
- The destination data width is equal to the source data width.
- the number of transfers in a single DMA cycle can be programmed from 1 to 1024
- The transfer address increment can be greater than the data width
- It has a single output to indicate when an ERROR condition occurs on the AHB bus.
- In the Baochip-1x, the channel count is 8.

## MDMA Access Domain

| Components |  Address   | MDMA |
|:----------:|:----------:|:----:|
|    iTCM    | 0x00000000 |  W   |
|    dTCM    | 0x20000000 |  WR  |
|    SCE     | 0x40020000 |  W   |
|   IFRAM0   | 0x50000000 |  WR  |
|   IFRAM1   | 0x50020000 |  WR  |
|   SRAM0    | 0x61000000 |  WR  |
|   SRAM1    | 0x61100000 |  WR  |
|    XIP     | 0x70000000 |  WR  |

## MDMA Interrupts

- NVIC IRQn: 17

## MDMA Channel Control Data Structure

You must provide an area of system memory to contain the channel control data structure. This system memory must:

- provide a contiguous area of system memory that the controller can access
- have a base address that is an integer multiple of the total size of the channel
- control data structure.
- Permitted base addresses for the primary data structure: 0xXXXXXX00

The *DMA* controller uses the system memory to enable it to access two pointers and the control information that it requires for each channel. The following subsections describe these 32-bit memory locations and how the controller calculates the DMA transfer address:

- Source data end pointer
- Destination data end pointer
- Control data configuration
- Address calculation

### System Memory Map

> ![MDMA system memory map](images/mdma-system-memory-map.png)

### Source Data End Pointer

The src_data_end_ptr memory location contains a pointer to the end address of the source data.

|        31        | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| src_data_end_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|        15        | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| src_data_end_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31:0\] Pointer to the end address of the source data

### Destination Data End Pointer

The dst_data_end_ptr memory location contains a pointer to the end address of the destination data.

|        31        | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| dst_data_end_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|        15        | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| dst_data_end_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31:0\] Pointer to the end address of the destination dat

**Note**

The controller does not write to this memory location (Source and destination data end pointer).

Before the controller can perform a DMA transfer, you must program this memory location with the end address of the destination and source data. The controller reads this memory location when it starts a DMA transfer.

### Control Data Configuration

For each DMA transfer, the channel_cfg memory location provides the control information for the controller.

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| dst_inc |  | dst_size |  | src_inc |  | src_size |  |  |  |  |  |  |  | R\_ |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| power |  | N_minus_1 |  |  |  |  |  |  |  |  |  |  | Cycle_ctrl |  |  |

- Bit \[31:30\] dst_inc Destination address increment.
- Bit \[27:26\] src_inc Source address increment.

> The address increment depends on the source data width as follows:

**Source data width = byte**

> b00 = byte.
>
> b01 = halfword.
>
> b10 = word.
>
> b11 = no increment.
>
> Address remains set to the value that the dst_data_end_ptr/ src_data_end_ptr memory location contains.
>
> **Source data width = halfword**
>
> b00 = reserved.
>
> b01 = halfword.
>
> b10 = word.
>
> b11 = no increment.
>
> Address remains set to the value that the dst_data_end_ptr/ src_data_end_ptr memory location contains.
>
> **Source data width = word**
>
> b00 = reserved.
>
> b01 = reserved.
>
> b10 = word.
>
> b11 = no increment.
>
> Address remains set to the value that the dst_data_end_ptr/ src_data_end_ptr memory location contains.

- Bit \[29:28\] dst_size Destination data size.
- Bit \[25:24\] src_size Set the bits to match the size of the source data:

> b00 = byte
>
> b01 = halfword
>
> b10 = word
>
> b11 = reserved.

- Bit \[17:14\] R_power Set these bits to control how many DMA transfers can occur before the controller rearbitrates.

> The possible arbitration rate settings are:

- b0000 Arbitrates after each DMA transfer.
- b0001 Arbitrates after 2 DMA transfers.
- b0010 Arbitrates after 4 DMA transfers.
- b0011 Arbitrates after 8 DMA transfers.
- b1010-b1111 Arbitrates after 1024 DMA transfers. This means that no arbitration occurs during the DMA transfer because the maximum transfer size is 1024.
- Bit \[13:4\] **n_minus_1** Prior to the DMA cycle commencing, these bits represent the total number of DMA transfers that the DMA cycle contains. You must set these bits according to the size of DMA cycle that you require.

> The 10-bit value indicates the number of DMA transfers, minus one. The possible values are:
>
> b000000000 = 1 DMA transfer
>
> b000000001 = 2 DMA transfers
>
> b000000010 = 3 DMA transfers
>
> ….
>
> b111111111 = 1024 DMA transfers.
>
> The controller updates this field immediately prior to it entering the arbitration process. This enables the controller to store the number of outstanding DMA transfers that are necessary to complete the DMA cycle.

- Bit \[2:0\] **cycle_ctrl** The operating mode of the DMA cycle. The modes are:
  - **b000 Stop**.

> Indicates that the data structure is invalid.

- **b001 Basic**.

> The controller must receive a new request, prior to it entering the arbitration process, to enable the DMA cycle to complete.

- **b010 Auto-request**.

> The controller automatically inserts a request for the appropriate channel during the arbitration process. This means that the initial request is sufficient to enable the DMA cycle to complete.

- **b011 Ping-pong**.

> The controller performs a DMA cycle using one of the data structures. After the DMA cycle completes, it performs a DMA cycle using the other data structure. After the DMA cycle completes and provided that the host processor has updated the original data structure, it performs a DMA cycle using the original data structure. The controller continues to perform DMA cycles until it either reads an invalid data structure or the host processor changes the cycle_ctrl bits to b001 or b010.

- **b100 Memory scatter/gather.**

> When the controller operates in memory scatter-gather mode, you must only use this value in the primary data structure.

- **b101 Memory scatter/gather.**

> When the controller operates in memory scatter-gather mode, you must only use this value in the alternate data structure.

- **b110 Peripheral scatter/gather.**

> When the controller operates in peripheral scatter-gather mode, you must only use this value in the primary data structure.

- **b111 Peripheral scatter/gather.**

> When the controller operates in peripheral scatter-gather mode, you must only use this value in the alternate data structure.

**Note**

At the start of a DMA cycle, or DMA transfer, the controller fetches the channel_cfg from system memory. After it performs N, transfers it stores the updated channel_cfg in system memory.

The controller does not support a dst_size value that is different to the src_size value. If it detects a mismatch in these values, it uses the src_size value for source and destination and when it next updates the n_minus_1 field, it also sets the dst_size field to the same as the src_size field.

After the controller completes the N transfers it sets the cycle_ctrl field to b000, to indicate that the channel_cfg data is invalid. This prevents it from repeating the same DMA transfer.

### Address Calculation

To calculate the source address of a DMA transfer, the controller performs a left shift operation on the n_minus_1 value by a shift amount that src_inc specifies, and then subtracts the resulting value from the source data end pointer. Similarly, to calculate the destination address of a DMA transfer, it performs a left shift operation on the n_minus_1 value by a shift amount that dst_inc specifies, and then subtracts the resulting value from the destination end pointer.

Depending on the value of src_inc and dst_inc, the source address and destination address can be calculated using the equations:

- **src_inc=b00 and dst_inc=b00**
  - source address = src_data_end_ptr - n_minus_1
  - destination address = dst_data_end_ptr - n_minus_1.
- **src_inc=b01 and dst_inc=b01**
  - source address = src_data_end_ptr - (n_minus_1 \<\< 1)
  - destination address = dst_data_end_ptr - (n_minus_1 \<\< 1).
- **src_inc=b10 and dst_inc=b10**
  - source address = src_data_end_ptr - (n_minus_1 \<\< 2)
  - destination address = dst_data_end_ptr - (n_minus_1 \<\< 2).
- **src_inc=b11 and dst_inc=b11**
  - source address = src_data_end_ptr
  - destination address = dst_data_end_ptr.

## MDMA Registers

| Addresses | 0x4001 1000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| DMA_STAT | 0x0000 | 32 | SR | RO |  | DMA status |
| DMA_CFG | 0x0004 | 32 | CR | WO | \- | DMA configuration |
| DMA_CTRL_BASE_PTR | 0x0008 | 32 | CR | R/W | 00000000 | Channel control data base pointer |
| DMA_ALT_BASE_PTR | 0x000C | 32 | SR | RO |  | Channel alternate control data base pointer |
| DMA_CH_WREQ_STAT | 0x0010 | 32 | SR | RO | 00000000 | Channel wait on request status |
| DMA_CH_SW_REQ | 0x0014 | 32 | CR | WO | \- | Channel software request |
| DMA_CH_REQMASK_SET | 0x0020 | 32 | CR | R/W | 00000000 | *Channel request mask set* |
| DMA_CH_REQMASK_CLR | 0x0024 | 32 | CR | WO | \- | *Channel request mask clear* |
| DMA_CH_ENSET | 0x0028 | 32 | CR | R/W | 00000000 | Channel enable set |
| DMA_CH_ENCLR | 0x002C | 32 | CR | WO | \- | Channel enable clear |
| DMA_CH_PRIALT_SET | 0x0030 | 32 | CR | R/W | 00000000 | Channel primary-alternate set |
| DMA_CH_PRIALT_CLR | 0x0034 | 32 | CR | WO | \- | Channel primary-alternate clear |
| DMA_CH_PRIO_SET | 0x0038 | 32 | CR | R/W | 00000000 | Channel priority set |
| DMA_CH_PRIO_CLR | 0x003C | 32 | CR | WO | \- | Channel priority clear |

| Addresses | 0x4001 2000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| DMA_CH_EVSEL0 | 0x0000 | 32 | CR | R/W | 0x00000000 | event selection for each channel |
| DMA \_CH_EVSEL1 | 0x0004 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_EVSEL2 | 0x0008 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_EVSEL3 | 0x000C | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_EVSEL4 | 0x0010 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_EVSEL5 | 0x0014 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_EVSEL6 | 0x0018 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_EVSEL7 | 0x001C | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ0 | 0x0020 | 32 | CR | R/W | 0x00000000 | dma req func enable |
| DMA_CH_REQ1 | 0x0024 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ2 | 0x0028 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ3 | 0x002C | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ4 | 0x0030 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ5 | 0x0034 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ6 | 0x0038 | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_REQ7 | 0x003C | 32 | CR | R/W | 0x00000000 |  |
| DMA_CH_SR_REQ0 | 0x0040 | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ1 | 0x0044 | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ2 | 0x0048 | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ3 | 0x004C | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ4 | 0x0050 | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ5 | 0x0054 | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ6 | 0x0058 | 32 | SR | R | 0x00000000 |  |
| DMA_CH_SR_REQ7 | 0x005C | 32 | SR | R | 0x00000000 |  |

5.
6.
7.  1.
    2.
    3.
    4.

### DMA_STAT

- Description: The Register returns the status of the controller
- Address Offset: 0x0000
- Reset Value: -

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |  23   | 22  | 21  |     20      | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|:---:|:---:|:-----------:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |       |     |     | chnls_minus |     |     |     |     |
| 15  | 14  | 13  | 12  | 11  | 10  |  9  |  8  |   7   |  6  |  5  |      4      |  3  |  2  |  1  |  0  |
|     |     |     |     |     |     |     |     | state |     |     |             |     |     |     | en  |

- Bit \[20:16\] chnls_minus1 Number of available DMA channels minus one.

> For example:
>
> b00000 = controller configured to use 1 DMA channel
>
> b00001 = controller configured to use 2 DMA channels
>
> b11111 = controller configured to use 32 DMA channels.

- Bit \[7:4\] state Current state of the control state machine.

> State can be one of the following:
>
> b0000 = idle
>
> b0001 = reading channel controller data
>
> b0010 = reading source data end pointer
>
> b0011 = reading destination data end pointer
>
> b0100 = reading source data
>
> b0101 = writing destination data
>
> b0110 = waiting for DMA request to clear
>
> b0111 = writing channel controller data
>
> b1000 = stalled
>
> b1001 = done
>
> b1010 = peripheral scatter-gather transition
>
> b1011-b1111 = undefined.

- Bit \[0\] master_enable Enable status of the controller:

> 0 = controller is disabled
>
> 1 = controller is enabled.

### DMA_CFG

- Description: The Register controls the configuration of the controller..
- Address Offset: 0x0004
- Reset Value: -

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | en  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:5\] Reserved
- Bit \[0\] master_enable Enable for the controller:

> 0 = disables the controller
>
> 1 = enables the controller.

### DMA_CTRL_BASE_PTR

- Description: Configure Channel control data base pointer Register
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

|      31       | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| ctrl_base_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|      15       | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| ctrl_base_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit \[31:8\] ctrl_base_ptr Pointer to the base address of the primary data structure.

Note

Permitted base addresses for the primary data structure: 0xXXXXXX00

### DMA_ALT_BASE_PTR

- Description: The read-only Register returns the base address of the alternate data structure.
- Address Offset: 0x000C
- Reset Value: -

|        31         | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| alt_ctrl_base_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|        15         | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| alt_ctrl_base_ptr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit \[31:0\] alt_ctrl_base_ptr Base address of the alternate data structure

### DMA_CH_WREQ_STAT

- Description: The read-only Register returns *Channel wait on request status*
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] dma_waitonreq_status Channel\[0-7\] wait on request status.

> Read as:
>
> Bit \[*x*\] = 0 dma_waitonreq\[C\] is LOW.
>
> Bit \[*x*\] = 1 dma_waitonreq\[C\] is HIGH.

### DMA_CH_SW_REQ

- Description: The Register enables you to generate a software DMA request
- Address Offset: 0x0014
- Reset Value: -

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_sw_request Set the appropriate bit to generate a software DMA request on the corresponding DMA channel\[0-7\].

> Write as:
>
> Bit \[*x*\] = 0 Does not create a DMA request for channel C.
>
> Bit \[*x*\] = 1 Creates a DMA request for channel C.
>
> Writing to a bit where a DMA channel is not implemented does not create a DMA request for that channel.

### DMA_CH_REQMASK_SET

- Description: The read/write Register disables dma requests.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_req_mask_set Returns the request mask status of **dma_req**, or disables the corresponding channels\[7-0\] from generating DMA requests.

> **Read as:**
>
> Bit \[*x*\] = 0 External requests are enabled for channel C.
>
> Bit \[*x*\] = 1 External requests are disabled for channel C.
>
> **Write as:**
>
> Bit \[*x*\] = 0 No effect. Use the DMA_CH_REQMSAK_CLR Register to enable DMA requests.
>
> Bit \[*x*\] = 1 Disables **dma_req\[C\]** from generating DMA requests.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

### DMA_CH_REQMASK_CLR

- Description: The write-only Register enables enables **dma_req** generate a request.
- Address Offset: 0x0024
- Reset Value: -

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_req_mask_clr Set the appropriate bit to enable DMA requests for the channel corresponding to **dma_req**.

> **Write as:**
>
> Bit \[x\] = 0 No effect. Use the DMA_CH_REQMSAK_SET Register to disable dma_req from generate DMA requests.
>
> Bit \[*x*\] = 1 Enables **dma_req** to generate DMA requests.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

### DMA_CH_ENSET

- Description: The read/write Register enables you to enable a DMA channel.
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_enable_set Returns the enable status of the channels, or enables the corresponding channels\[7-0\].

> **Read as:**
>
> Bit \[*x*\] = 0 Channel C is disabled.
>
> Bit \[*x*\] = 1 Channel C is enabled.
>
> **Write as:**
>
> Bit \[*x*\] = 0 No effect. Use the DMA_CH_ENCLR Register to disable a channel.
>
> Bit \[*x*\] = 1 Enables channel C.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

### DMA_CH_ENCLR

- Description: The write-only Register enables you to disable a DMA channel.
- Address Offset: 0x002C
- Reset Value: -

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_enable_clr Set the appropriate bit to disable the corresponding DMA channel.

> **Write as:**
>
> Bit \[x\] = 0 No effect. Use the DMA_CH_ENSET Register to enable DMA channels.
>
> Bit \[*x*\] = 1 Disables channel x.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

**Note**

The controller disables a channel, by setting the appropriate bit, when either:

- it completes the DMA cycle
- it reads a channel_cfg memory location which has cycle_ctrl = b000
- an ERROR occurs on the AHB-Lite bus.

### DMA_CH_PRIALT_SET

- Description: The read/write Register enables you to configure a DMA channel to use the alternate data structure.
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_pri_alt_set Returns the channel control data structure status, or selects the alternate data structure for the corresponding DMA channel.

> **Read as:**
>
> Bit\[x\]= 0 DMA channel x is using the primary data structure.
>
> Bit\[x\]= 1 DMA channel x is using the alternate data structure.
>
> **Write as:**
>
> Bit\[x\]= 0 No effect. Use the DMA_CH_PRIALT_CLR Register to set bit \[x\] to 0.
>
> Bit\[x\]= 1 Selects the alternate data structure for channel x.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

**Note**

The controller toggles the value of the chnl_pri_alt_set \[x\] bit after it completes:

- the four transfers that the primary data structure specifies for a memory scatter-gather, or peripheral scatter-gather, DMA cycle
- all the transfers that the primary data structure specifies for a ping-pong DMA cycle
- all the transfers that the alternate data structure specifies for the following DMA cycle
- types:
  - ping-pong
  - memory scatter-gather
  - peripheral scatter-gather

### DMA_CH_PRIALT_CLR

- Description: The write-only Register enables you to configure a DMA channel to use the primary data structure.
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_pri_alt_clr Set the appropriate bit to select the primary data structure for the corresponding DMA channel.

> **Write as:**
>
> Bit\[x\]=0 No effect. Use the DMA_CH_PRIALT_CLR Register to select the alternate data structure.
>
> Bit\[x\]=1 Selects the primary data structure for channel x.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

### DMA_CH_PRIO_SET

- Description: The read/write Register enables you to configure a DMA channel to use the high priority level.
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_priority_set Returns the channel priority mask status, or sets the channel priority to high.

> **Read as:**
>
> Bit\[x\] = 0 DMA channel x is using the default priority level.
>
> Bit\[x\] = 1 DMA channel xx is using a high priority level.
>
> **Write as:**
>
> Bit\[x\] = 0 No effect. Use the DMA_CH_PRIO_CLR Register to set channelxx to the default priority level.
>
> Bit\[x\] = 1 Channel x uses the high priority level.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

### DMA_CH_PRIO_CLR

- Description: The write-only Register enables you to configure a DMA channel to use the default priority level.
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] chnl_priority_clr Set the appropriate bit to select the default priority level for the specified DMA channel.

> **Write as:**
>
> Bit\[x\] = 0 No effect. Use the DMA_CH_PRIO_SET Register to set channel x to the high priority level.
>
> Bit\[x\] = 1 Channel x uses the default priority level.
>
> Writing to a bit where a DMA channel is not implemented has no effect.

### DMA_CH_EVSELx [0-7]

- Description: event selection Register for each channel
- Address Offset: 0x0000+0x04\*x
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |      23      | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | event source |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7:0\] Event source Event selection for each channel

> Notes:
>
> MDMA event is offset by IRQn+16 to take in account of 16 internal exceptions of Cortex M7

### DMA_CH_REQx[0-7]

- Description: Request enable for each channel
- Address Offset: 0x0020+0x04\*x
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |  20  |  19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:----:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     | wait | sreg | reg | mod | en  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bits 0: cr_en dma req func enable
- Bits 1: cr_mode
  - 0: ev signal as req
  - 1: ev rise edge as req
- Bits 2: cr_reqen dma req enable
- Bits 3: cr_sreqen dma sreq enable
- Bits 4: waiton wait on mode of req function enable

### DMA_CH_SR_REQx[0-7]

- Description: Request status Register for each channel
- Address Offset: 0x0040+0x04\*x
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |      19      | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------------:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |  F  | queue length |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bits \[3:0\]: queue length
- Bits 4:
  - queue length overflow flag (once the quelen \> 1, the flag will be asserted. The flag will be clr when the cr_en is disabled or the cr_mode = 0
  - Queue length overflow might cause request missing for MDMA.
