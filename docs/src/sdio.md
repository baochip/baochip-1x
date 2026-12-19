# Secure Digital Input and Output (SDIO)

## SDIO Introduction

## SDIO Main Features

- Card support for three different databus modes: 1-bit (default), 4-bit.
- Full compliance with *SD memory card specifications version 4.1.*
  - speed limited to maximum allowed I/O speed, SPI mode and UHS-II mode not supported.
- Full compliance with SDIO card specification version 4.0.
  - Card support for two different databus modes: 1-bit (default) and 4-bit.
  - speed limited to maximum allowed I/O speed, SPI mode and UHS-II mode not supported.
- Data transfer up to 100 Mbyte/s for the 4-bit mode.
  - Depending maximum allowed I/O speed.

## SDIO Interrupts

- Each SDIO module supports 2 interrupts:
  - s_rx_ch_events: DMA RX channel receives data full
  - s_tx_ch_events: DMA TX channel finish sending data
- Note:
  - Eot event, means end of transfer.
- SDIO interrupts IRQn table:

|      | s_rx_ch_events | s_tx_ch_events | s_sdio_eot | s_sdio_err |
|------|:--------------:|:--------------:|:----------:|:----------:|
| SDIO |      112       |      113       |    114     |    115     |

## SDIO Registers

| Addresses | 0x5010 D000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| **Register Name** | **Offset** | **Size** | **Type** | **Access** | **Default** | **Description** |
| SDIO_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000　 | RX SDIO uDMA transfer address of associated buffer |
| SDIO_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000　 | RX SDIO uDMA transfer size of buffer |
| SDIO_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000004 | RX SDIO uDMA transfer configuration |
| SDIO_TX_SADDR | 0x0010 | 32 | Config | R/W | 0x00000000　 | TX SDIO uDMA transfer address of associated buffer |
| SDIO_TX_SIZE | 0x0014 | 32 | Config | R/W | 0x00000000　 | TX SDIO uDMA transfer size of buffer |
| SDIO_TX_CFG | 0x0018 | 32 | Config | R/W | 0x00000000　 | TX SDIO uDMA transfer configuration |
| SDIO_CMD_OP | 0x0020 | 11 | 　 | W | 　 | SDIO command |
| SDIO_CMD_ARG | 0x0024 | 32 | 　 | W | 　 | SDIO argument |
| SDIO_DATA_SETUP | 0x0028 | 26 | 　 | W | 　 | Data transfer setup |
| SDIO_START | 0x002C | 1 | 　 | W | 　 | Start |
| SDIO_RSP0 | 0x0030 | 32 | 　 | R | 　 | Response byte0 |
| SDIO_RSP1 | 0x0034 | 32 | 　 | R | 　 | Response byte1 |
| SDIO_RSP2 | 0x0038 | 32 | 　 | R | 　 | Response byte2 |
| SDIO_RSP3 | 0x003C | 32 | 　 | R | 　 | Response byte3 |
| SDIO_CLK_DIV | 0x0040 | 9 | 　 | R/W | 　 | Clock Divider |
| SDIO_STATUS | 0x0044 | 9 | 　 | R/W | 　 | STATUS |
| SDIO_TIMEOUT | 0x0048 | 20 | 　 | W | 　 | Data TimeOut |

### SDIO_RX_SADDR

- Description: SDIO RX transfer address of associated buffer
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: RX_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address.

### SDIO_RX_SIZE

- Description: SDIO RX transfer size of buffer
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

| 31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |   19    | 18  | 17  | 16  |
|---------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|:-------:|:---:|:---:|:---:|
|         |     |     |     |     |     |     |     |     |     |     |     | RX-SIZE |     |     |     |
| 15      | 14  | 13  | 12  | 11  | 10  | 9   | 8   | 7   | 6   | 5   | 4   |    3    |  2  |  1  |  0  |
| RX_SIZE |     |     |     |     |     |     |     |     |     |     |     |         |     |     |     |

- Bit\[19-0\]: RX_SIZE (R/W) Buffer size in bytes. (1MBytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### SDIO_RX_CFG

- Description: SDIO RX transfer configuration
- Address Offset: 0x0008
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
  - 00: +1 (8 bits)
  - 01: +2 (16 bits)
  - 10: +4 (32 bits)(default)
  - 11: +0
- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### SDIO_TX_SADDR

- Description: SDIO TX transfer address of associated buffer
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| TX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: TX_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### SDIO_TX_SIZE

- Description: SDIO TX transfer size of buffer
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |   19    | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|
|         |     |     |     |     |     |     |     |     |     |     |     | TX-SIZE |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |    3    |  2  |  1  |  0  |
| TX_SIZE |     |     |     |     |     |     |     |     |     |     |     |         |     |     |     |

- Bit\[19-0\]: TX_SIZE (R/W) Buffer size in bytes. (1MBytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### SDIO_TX_CFG

- Description: SDIO TX transfer configuration
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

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
  - 00: +1 (8 bits)
  - 01: +2 (16 bits)
  - 10: +4 (32 bits) (default)
  - 11: +0
- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### SDIO_CMD_OP

- Description: SDIO command opcode
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  |   29   | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  |      18      | 17  | 16  |
|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------------:|:---:|:---:|
|     |     | CMD_OP |     |     |     |     |     |     |     |     |     |     | CMD_RSP_TYPE |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bits\[17-16\]
- Bits\[13-8\]: CMD_OP: SDIO command opcode
- Bits\[2-0\]: CMD_RSP_TYPE: Response Type:
  - 000: No Responce
  - 001: 48 bits with CRC, R1 Response type
  - 010: 48 bits no CRC, R3 Response type
  - 011: 136bits, R2 Response type
  - 100: 48 bits with BUSY check,R1b Response type

### SDIO_CMD_ARG

- Description: SDIO command argument
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| CMD_ARG |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| CMD_ARG |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bits\[31-0\]: CMD_ARG Argument to be sent with the command

### SDIO_DATA_SETUP

- Description: SDIO Data transfer setup
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  |     25     | 24  | 23  | 22  | 21  | 20  | 19  |  18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:----------:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:---:|:---:|
|           |     |     |     |     |     | BLOCK_SIZE |     |     |     |     |     |     |      |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |     9      |  8  |  7  |  6  |  5  |  4  |  3  |  2   |  1  |  0  |
| BLOCK_NUM |     |     |     |     |     |            |     |     |     |     |     |     | QUAD | RWN | EN  |

- Bits\[25-16\]: 16:25 BLOCK_SIZE Sets the block size
- Bits\[15-8\]: BLOCK_NUM Sets the number of blocks to be sent
- Bits2: DATA_QUAD Enables QUAD mode
- Bits1: DATA_RWN Selects the direction of transfer:
  - -0: write
  - -1: read
- Bits0: DATA_EN Enables Data transfer for current command

### SDIO_START

- Description: SDIO start
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |  S  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bits0: START Starts the SDIO transfer

### SDIO_RSP0

- Description: SDIO Response byte0
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| SDIO_RSP0 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| SDIO_RSP0 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bits \[31-0\]: SDIO_RSP0, Bytes0..3 of response

### SDIO_RSP1

- Description: SDIO Response byte1
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| SDIO_RSP1 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| SDIO_RSP1 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bits \[31-0\]: SDIO_RSP1, Bytes4..7 of response

### SDIO_RSP2

- Description: SDIO Response byte2
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| SDIO_RSP2 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| SDIO_RSP2 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bits\[31-0\]: SDIO_RSP2, Bytes8..11 of response

### SDIO_RSP3

- Description: SDIO Response byte3
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| SDIO_RSP3 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| SDIO_RSP3 |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bits\[31-0\]: SDIO_RSP3, Bytes12..15 of response

### SDIO_CLK_DIV (undefined)

- Description: SDIO Clock Divider
- Address Offset: 0x0040
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     | EN  | VAL |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bits\[7-0\]:Clock Divider Value
- Bits\[8\]: enable

### SDIO_STATUS

- Description: SDIO status
- Address Offset: 0x0044
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
|  |  | DATA_ERR_STATUS |  |  |  |  |  |  |  | CMD_ERR_STATUS |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|  |  |  |  |  |  |  |  |  |  |  |  |  |  | ERROR | EOT |

- Bits\[29-24\]: DATA_ERR_STATUS: Indicate the error status of the transfer of data :
  - -000000: no error
  - -000001: Response Time Out
- Bits\[21-16\]: CMD_ERR_STATUS Indicate the error status of the transfer of command :
  - 000000: no error
  - 000001: Response Time Out
  - 000010: Response Wrong Direction
  - 000100: Response Busy Timeout
- Bit\[1\]: ERROR Indicate the error of the transfer of command or data :
  - 0: no error
  - 1: error
- Bit\[0\]: EOT Indicate the end of the transfer of command or data :
  - 0: not end
  - 1: end

### SDIO_TIMEOUT

- Description: SDIO Data Timeout Register
- Address Offset: 0x0048
- Reset Value: 0x0000 0000

|      31       | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Timeout Value |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bits\[19-0\]: Timeout value, how many clk.
