# Inter-Integrated Circuit Interface (I2C)

## I2C Introduction

The I2C(inter-integrated circuit) bus interface handles communications between the microcontroller and the serial I2C bus. It provides multimaster capability, and controls all I2C bus-specific sequencing, protocol, arbitration and timing.

DMA can be used to reduce CPU overload.

| I2C Model Name |  Addresses  | NVIC IRQn | Description             |
|:--------------:|:-----------:|:---------:|:------------------------|
|      I2C0      | 0x5010 9000 |   96~99   | I2C0 Register addresses |
|      I2C1      | 0x5010 A000 |  100~103  | I2C1 Register addresses |
|      I2C2      | 0x5010 B000 |  104~107  | I2C2 Register addresses |
|      I2C3      | 0x5010 C000 |  108~111  | I2C3 Register addresses |

## I2C Main Features

- DMA read or send data
- 3 channel RX/TX/CMD
- Program complex transactions without a processor core.

## I2C Interrupts

- Each I2C module supports 2 interrupts:
  - s_rx_ch_events: DMA RX channel receives data full
  - s_tx_ch_events: DMA TX channel finish sending data
- Note:
  - rx/tx/cmd data channel event, same with the channels of other peripherals.
  - Eot event, means end of transfer. It will be set when s_cmd_eot command is executed.
  - Also 2 additional events are NACK/ERR.
- I2C interrupts IRQn table:

|      | s_rx_ch_events | s_tx_ch_events | s_cmd_ch_event | s_i2c_eot | NACK | ERR |
|------|:--------------:|:--------------:|:--------------:|:---------:|:----:|:---:|
| I2C0 |       96       |       97       |       98       |    99     | 184  | 188 |
| I2C1 |      100       |      101       |      102       |    103    | 185  | 189 |
| I2C2 |      104       |      105       |      106       |    107    | 186  | 190 |
| I2C3 |      108       |      109       |      110       |    111    | 187  | 191 |

## I2C Command List

The I2C uDMA peripheral has two uDMA channels. The RX channel is used to write the data received from an external I2C device to a configured memory location. The TX channel is used to fetch a mixture of configuration commands for the I2C peripheral and actual TX data to send to the external I2C device. The following list contains all possible uDMA commands. The arguments of these commands are supposed to follow the command byte contiguously as follows:

> ![I2C command sequence diagram](images/i2c-command-list.png)

| CMD Name | OP Code | Parameter | CMD Description |
|----|:--:|----|----|
| I2C_CMD_START | 0x0 | / | I2C Start of Transfer command |
| I2C_CMD_STOP | 0x2 | / | I2C End of Transfer command. |
| I2C_CMD_RD_ACK | 0x4 | / | I2C receive data and acknowledge command. |
| I2C_CMD_RD_NACK | 0x6 | / | I2C receive data and not acknowledge command. |
| I2C_CMD_WR | 0x8 | 1 byte or many bytes | I2C send data and wait acknowledge command |
| I2C_CMD_WAIT | 0xA | 1 byte | I2C wait dummy cycles command. |
| I2C_CMD_RPT | 0xC | 1 byte | I2C next command repeat command. |
| I2C_CMD_CFG | 0xE | 2 bytes | I2C configuration command. |
| I2C_CMD_WAIT_EV | 0x1 | 1 byte | I2C wait uDMA external event command. |
| I2C_CMD_WRB | 0x7 | 1 byte | I2C write one byte command |
| I2C_CMD_EOT | 0x9 | 1 byte | I2C End of Transmission command |

### I2C_CMD_START

- Command Description: I2C Start of Transfer command
- Parameter: None

| 31 24 | 23 16 | 15 8 | 7 0 |
|:------|:------|:-----|:----|
| 00H   |       |      |     |

### I2C_CMD_STOP

- Command Description: I2C End of Transfer command
- Parameter: None

| 31 24 | 23 16 | 15 8 | 7 0 |
|:------|:------|:-----|:----|
| 20H   |       |      |     |

### I2C_CMD_RD_ACK

- Command Description: I2C receive data and acknowledge command
- Parameter: None

| 31 24 | 23 16 | 15 8 | 7 0 |
|:------|:------|:-----|:----|
| 40H   |       |      |     |

### I2C_CMD_RD_NACK

- Command Description: I2C receive data and not acknowledge command
- Parameter: None

| 31 24 | 23 16 | 15 8 | 7 0 |
|:------|:------|:-----|:----|
| 60H   |       |      |     |

### I2C_CMD_WR

- Command Description: I2C send data and wait acknowledge command.
- Parameter: The value following the I2C_CMD_WR command indicates byte value to transmit or multiple byte values to transmit if this command is preceded by a I2C_CMD_RPT command.

Parameter Size: 1 byte or many bytes if preceded by a I2C_CMD_RPT command.

| 31 24 | 23 16 | 15 8 | 7 0 |
|:------|:------|:-----|:----|
| 80H   |       |      |     |

### I2C_CMD_WAIT

- Command Description: I2C wait dummy cycles command.
- Parameter: The value following the I2C_CMD_WAIT command indicates I2C dummy clock cycles value.
- Parameter Size: 1 byte

| 31 24 | 23 16 | 15 8 | 7 0                |
|:------|:------|:-----|:-------------------|
| A0H   |       |      | dummy clock cycles |

### I2C_CMD_RPT

- Command Description: I2C next command repeat command.
- Parameter: The value following the I2C_CMD_RPT command indicates number of times to repeat next command.
- Parameter Size: 1 byte

| 31 24 | 23 16 | 15 8 | 7 0          |
|:------|:------|:-----|:-------------|
| C0H   |       |      | Repeat times |

### I2C_CMD_CFG

- Command Description: I2C configuration command.
- Parameter: The value following the I2C_CMD_CFG command indicates I2C clock divider 16bits value related to SoC clock frequency. MSB byte is sent first.
- Parameter Size: 2 bytes

| 31 24 | 23 16 | 15 8             | 7 0              |
|:------|:------|:-----------------|:-----------------|
| E0H   |       | Clock Divider HI | Clock Divider LO |

- I2C CLK = SoC clock / Clock Divider /4

### I2C_CMD_WAIT_EV

- Command Description: I2C wait uDMA external event command.
- Parameter: The value following the I2C_CMD_WAIT_EV command indicates selected uDMA external event ID.
- Parameter Size: 1 byte (bit\[1:0\] – event_id)

| 31 24 | 23 16 | 15 8 | 7 2 1 0 |          |
|:------|:------|:-----|:--------|:---------|
| 10H   |       |      |         | Event id |

### I2C_CMD_WRB

- Command Description: I2C write one byte commandParameter: The value following the I2C_CMD_WRB command indicates the byte to be written.
- Parameter Size: 1 byte

| 31 24 | 23 16 | 15 8 |  7 0  |
|:------|:------|:-----|:-----:|
| 70H   |       |      | value |

### I2C_CMD_EOT

- Command Description: I2C End of Transfer command, after executing the command, SDA is pulled high, SCL is pulled low.
- Parameter Size: 1

| 31 24 | 23 16 | 15 8 | 7 0 |
|:------|:------|:-----|-----|
| 90H   |       |      |     |

## I2C Registers

| Addresses | SPIX Register addresses |  |  |  |  |  |
|---|---|---|---|---|---|---|
| Register Name | Offset | Size | Type | Access | Default | Description |
| I2C_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000 | RX transfer address of associated buffer |
| I2C_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000 | RX transfer size of buffer |
| I2C_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000000 | RX transfer configuration |
| I2C_TX_SADDR | 0x0010 | 32 | Config | R/W | 0x00000000 | TX transfer address of associated buffer |
| I2C_TX_SIZE | 0x0014 | 32 | Config | R/W | 0x00000000 | TX transfer size of buffer |
| I2C_TX_CFG | 0x0018 | 32 | Config | R/W | 0x00000000 | TX transfer configuration |
| I2C_CMD_SADDR | 0x0020 | 32 | Config | R/W | 0x00000000 | CMD transfer address of<br>associated buffer |
| I2C_CMD_SIZE | 0x0024 | 32 | Config | R/W | 0x00000000 | CMD transfer size of buffer |
| I2C_CMD_CFG | 0x0028 | 32 | Config | R/W | 0x00000004 | CMD transfer configuration |
| I2C_STATUS | 0x0030 | 32 | Status | R/W | 0x00000000 | I2C Status register. |
| I2C_ACK_ STATUS | 0x0038 | 32 | Status | R/W | 0x00000000 | I2C ACK register. |

### I2C_RX_SADDR

- Description: RX transfer address of associated buffer.
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |    20    | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|:---:|
|          |     |     |     |     |     |     |     |     |     |     | RX_SADDR |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |    4     |  3  |  2  |  1  |  0  |
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |          |     |     |     |     |

- Bit\[20-0\]: RX_SADDR (R/W) RX buffer base address bitfield:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### I2C_RX_SIZE

- Description: RX transfer size of buffer.
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |   19    | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|
|         |     |     |     |     |     |     |     |     |     |     |     | RX-SIZE |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |    3    |  2  |  1  |  0  |
| RX_SIZE |     |     |     |     |     |     |     |     |     |     |     |         |     |     |     |

- Bit\[19-0\]: RX_SIZE (R/W) Buffer size in bytes. (1M Bytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### I2C_RX_CFG

- Description: RX transfer configuration.
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  |   21    | 20  | 19  | 18  | 17  |    16     |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---------:|
|     |     |     |     |     |     |     |     |     |     | PENDING | EN  |     |     |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: PENDING (R) Transfer pending in queue status flag:
  - 0: free
  - 1: pending
- Bit4: EN (R/W) Channel enable and start transfer:
  - 0: disable
  - 1: enable

> This signal is used also to queue a transfer if one is already ongoing.

- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### I2C_TX_SADDR

- Description: TX transfer address of associated buffer.
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |    20    | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|:---:|
|          |     |     |     |     |     |     |     |     |     |     | TX_SADDR |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |    4     |  3  |  2  |  1  |  0  |
| TX_SADDR |     |     |     |     |     |     |     |     |     |     |          |     |     |     |     |

- Bit\[31-0\]: TX_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### I2C_TX_SIZE

- Description: TX transfer size of buffer.
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |   19    | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|
|         |     |     |     |     |     |     |     |     |     |     |     | TX-SIZE |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |    3    |  2  |  1  |  0  |
| TX_SIZE |     |     |     |     |     |     |     |     |     |     |     |         |     |     |     |

- Bit\[19-0\]: TX_SIZE (R/W) Buffer size in bytes. (1M Bytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### I2C_TX_CFG

- Description: TX transfer configuration.
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  |   21    | 20  | 19  | 18  | 17  |    16     |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---------:|
|     |     |     |     |     |     |     |     |     |     | PENDING | EN  |     |     |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: PENDING (R) Transfer pending in queue status flag:
  - 0: free
  - 1: pending
- Bit4: EN (R/W) Channel enable and start transfer:
  - 0: disable
  - 1: enable

> This signal is used also to queue a transfer if one is already ongoing.

- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### I2C_CMD_SADDR

- Description: CMD transfer address of associated buffer.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
|  |  |  |  |  |  |  |  |  |  |  | CMD_SADDR |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| • CMD_SADDR |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit\[31-0\]: CMD_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### I2C_CMD_SIZE

- Description: CMD transfer size of buffer.
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |    19    | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|
|          |     |     |     |     |     |     |     |     |     |     |     | CMD-SIZE |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |    3     |  2  |  1  |  0  |
| CMD_SIZE |     |     |     |     |     |     |     |     |     |     |     |          |     |     |     |

- Bit\[19-0\]: CMD_SIZE (R/W) Buffer size in bytes. (1M Bytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### I2C_CMD_CFG

- Description: CMD transfer configuration.
- Address Offset: 0x0028
- Reset Value: 0x0000 0004

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  |   21    | 20  | 19  |    18    | 17  |    16     |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:--------:|:---:|:---------:|
|     |     |     |     |     |     |     |     |     |     | PENDING | EN  |     | DATASIZE |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: PENDING (R) Transfer pending in queue status flag:
  - 0: free
  - 1: pending
- Bit4: EN (R/W) Channel enable and start transfer:
  - 0: disable
  - 1: enable

> This signal is used also to queue a transfer if one is already ongoing.

- Bit\[2-1\]: DATASIZE (R/W) Channel transfer size used to increment uDMA buffer address pointer:
  - `10` (const): +4 (32 bits)
- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### I2C_STATUS

- Description: I2C Status register.
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  |    17    |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:----:|
|     |     |     |     |     |     |     |     |     |     |     |     |     | ACK | ARB_LOST | BUSY |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- ~~Bit2: ACK (R) I2C ack flag, can be polling for busy:~~
  - ~~0: ACK~~
  - ~~1: NAK~~
- Bit1: ARB_LOST (R/W) I2C arbitration lost status flag:
  - 0: no error
  - 1: arbitration lost error
- Bit0: BUSY (R/W) I2C bus busy status flag:
  - 0: no transfer on-going
  - 1: transfer on-going

### I2C_ACK_STATUS

- Description: I2C NACK register.
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | nack |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: NACK (R) I2C NACK flag:
  - 0: NO NACK
  - 1: NACK Received
