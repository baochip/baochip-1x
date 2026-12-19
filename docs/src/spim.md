# Serial Peripheral Interface Master (SPIM)

## SPIM Introduction

| SPI Model Name |  Addresses  | NVIC IRQn | Description              |
|:--------------:|:-----------:|:---------:|:-------------------------|
|     SPIM 0     | 0x5010 5000 |   80~83   | SPI0 Register addresses  |
|     SPIM 1     | 0x5010 6000 |   84~87   | SPI1 Register addresses  |
|     SPIM 2     | 0x5010 7000 |   88~91   | SPI 2 Register addresses |
|     SPIM 3     | 0x5010 8000 |   92~95   | SPI 3 Register addresses |

## SPIM Main Features

- DMA read or send data
- 3 channel RX/TX/CMD
- DMA buffer address pointer supports 8/16/32bit, 32bit(default).
- Programme complex transactions without a processor core.

## SPIM Interrupts

- Every SPIM module supports 4 interrupts:
  - s_rx_ch_events: DMA RX channel receives data full.
  - s_tx_ch_events: DMA TX channel finish sending data.
  - s_cmd_ch_events: DMA CMD channel finish.
  - s_spi_eot: End of transfer.
- SPIM interrupts IRQn table:

|       | s_rx_ch_events | s_tx_ch_events | s_cmd_ch_event | s_spi_eot |
|-------|:--------------:|:--------------:|:--------------:|:---------:|
| SPIM0 |       80       |       81       |       82       |    83     |
| SPIM1 |       84       |       85       |       86       |    87     |
| SPIM2 |       88       |       89       |       90       |    91     |
| SPIM3 |       92       |       93       |       94       |    95     |

## SPIM Command List

The SPI module uses a third uDMA channel (apart from the TX and RX channel) to supply it with a stream of simple configuration commands. This allows to programme complex transactions without involvement of a processor core. The processor prepares the stream of uDMA commands at an appropriate memory location. Then it configures the command channel and the TX/RX channel accordingly. The following list contains all possible uDMA commands.

| Command name | Parameter bit field | Bit offset | Bit width | Value | Description |
|---|---|---|---|---|---|
| SPI_CMD_CFG | CLKDIV | 0 | 8 | ARG | Sets the clock divider value |
| SPI_CMD_CFG | CPHA | 8 | 1 | ARG | Sets the clock phase:<br> - 1'b0:<br> - 1'b1: |
| SPI_CMD_CFG | CPOL | 9 | 1 | ARG | Sets the clock polarity:<br> - 1'b0:<br> - 1'b1: |
| SPI_CMD_CFG | SPI_CMD | 28 | 4 | 0x0 | Select the SPIM command to be processed. Here “CFG” |
| SPI_CMD_SOT | CS | 0 | 2 | 0x0 | Sets the Chip Select (CS):<br> - 2'b00: select csn0<br> - 2'b01: select csn1<br> - 2'b10: select csn2<br> - 2'b11: select csn3 |
| SPI_CMD_SOT | SPI_CMD | 28 | 4 | 0x1 | Select the SPIM command to be processed. Here “SOT” |
| SPI_CMD_SEND_CMD | DATA_VALUE | 0 | 16 | ARG | Sets the command to send. MSB must always be at bit15 also if cmd size is lower than 16 |
| SPI_CMD_SEND_CMD | DATA_SIZE | 16 | 4 | ARG | Size in bits of the command to send. The value written here is num bits – 1. |
| SPI_CMD_SEND_CMD | LSB | 26 | 1 | ARG | Sends the data starting from LSB |
| SPI_CMD_SEND_CMD | QPI | 27 | 1 | ARG | Sends the command using QuadSPI |
| SPI_CMD_SEND_CMD | SPI_CMD | 28 | 4 | 0x2 | Select the SPIM command to be processed. Here “SEND_CMD” |
| SPI_CMD_DUMMY | DUMMY_CYCLE | 16 | 5 | ARG | Number of dummy cycles to perform |
| SPI_CMD_DUMMY | SPI_CMD | 28 | 4 | 0x4 | Select the SPIM command to be processed. Here “DUMMY” |
| SPI_CMD_WAIT | EVENT_ID_CYCLE_COUNT | 0 | 7 for Cycle count<br>2 for Event ID | ARG | External event id or Number of wait cycles |
| SPI_CMD_WAIT | WAIT_TYPE | 8 | 2 | ARG | Type of wait:<br> -2’b00: wait a soc event selected by EVENT_ID<br> -2’b01: wait CYCLE_COUNT cycles<br> -2’b10: rfu<br> -2’b11: rfu |
| SPI_CMD_WAIT | SPI_CMD | 28 | 4 | 0x5 | Select the SPIM command to be processed. Here “WAIT” |
| SPI_CMD_TX_DATA | WORD_NUM | 0 | 16 | ARG | Number of words to send (Max 64K). The value written here is num words – 1. |
| SPI_CMD_TX_DATA | WORD_SIZE | 16 | 5 | ARG | Size in bits of each word sent. The value written here is num bits – 1. |
| SPI_CMD_TX_DATA | WORD_PER_TRANSF | 21 | 2 | ARG | Number of words transferred from L2 at each transfer<br> -2’b00: 1 word per transfer<br> -2’b01: 2 words per transfer<br> -2’b10: 4 words per transfer |
| SPI_CMD_TX_DATA | LSB | 26 | 1 | ARG | Sends the data starting from LSB |
| SPI_CMD_TX_DATA | QPI | 27 | 1 | ARG | Sends the command using QuadSPI |
| SPI_CMD_TX_DATA | SPI_CMD | 28 | 4 | 0x6 | Select the SPIM command to be processed. Here “TX_DATA” |
| SPI_CMD_RX_DATA | WORD_NUM | 0 | 16 | ARG | Number of words to receive (Max 64K). The value written here is num words – 1. |
| SPI_CMD_RX_DATA | WORD_SIZE | 16 | 5 | ARG | Size in bits of each word sent. The value written here is num bits – 1. |
| SPI_CMD_RX_DATA | WORD_PER_TRANSF | 21 | 2 | ARG | Number of words transferred from L2 at each transfer<br> -2’b00: 1 word per transfer<br> -2’b01: 2 words per transfer<br> -2’b10: 4 words per transfer |
| SPI_CMD_RX_DATA | LSB | 26 | 1 | ARG | Sends the data starting from LSB |
| SPI_CMD_RX_DATA | QPI | 27 | 1 | ARG | Sends the command using QuadSPI |
| SPI_CMD_RX_DATA | SPI_CMD | 28 | 4 | 0x7 | Select the SPIM command to be processed. Here “TX_DATA” |
| SPI_CMD_RPT | RPT_CNT | 0 | 16 | ARG | Number of repeat iterations(Max 64K) |
| SPI_CMD_RPT | SPI_CMD | 28 | 4 | 0x8 | Select the SPIM command to be processed. Here “RPT” |
| SPI_CMD_EOT | EVENT_GEN | 0 | 1 | ARG | Enable EOT event:<br> - 1'b0: disable<br> - 1'b1: enable |
| SPI_CMD_EOT | CS_KEEP | 1 | 1 | ARG | Kept CS Active after transaction:<br> - 1'b0: disable<br> - 1'b1: enable |
| SPI_CMD_EOT | SPI_CMD | 28 | 4 | 0x9 | Select the SPIM command to be processed. Here “EOT” |
| SPI_CMD_PRT_END | SPI_CMD | 28 | 4 | 0xA | Select the SPIM command to be processed. Here “RPT_END” |
| SPI_CMD_RX_CHECK | COMP_DATA | 0 | 16 | ARG | Data to compare. Max 16bits |
| SPI_CMD_RX_CHECK | STATUS_SIZE | 16 | 4 | ARG | Size in bits of the word to read. The value written here is num bits – 1. |
| SPI_CMD_RX_CHECK | CHECK_TYPE | 24 | 2 | ARG | Select check to process:<br> - 2'b00: compare bit a bit<br> - 2'b01: compare only ones<br> - 2'b10: compare only zeros |
| SPI_CMD_RX_CHECK | LSB | 26 | 1 | ARG | Receives the data starting from LSB |
| SPI_CMD_RX_CHECK | QPI | 27 | 1 | ARG | Receives the command using QuadSPI |
| SPI_CMD_RX_CHECK | SPI_CMD | 28 | 4 | 0xB | Select the SPIM command to be processed. Here “RX_CHECK” |
| SPI_CMD_FULL_DUPL | DATA_SIZE | 0 | 16 | ARG | Number of bits to send (Max 64Kbits). The value written here is num bits – 1. |
| SPI_CMD_FULL_DUPL | WORD_SIZE | 16 | 5 | ARG | Size in bits of each word in the transaction. The value written here is num bits – 1. |
| SPI_CMD_FULL_DUPL | WORD_PER_TRANSF | 21 | 2 | ARG | Number of words transferred from L2 at each transfer<br> -2’b00: 1 word per transfer<br> -2’b01: 2 words per transfer<br> -2’b10: 4 words per transfer |
| SPI_CMD_FULL_DUPL | LSB | 26 | 1 | ARG | Receives the data starting from LSB |
| SPI_CMD_FULL_DUPL | SPI_CMD | 28 | 4 | 0xC | Select the SPIM command to be processed. Here “FULL_DUPLEX” |

### SPI_CMD_CFG

- CMD Description: Sets the configuration for the SPI Master IP.

| 31 |  |  | 28 | 27 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 10 | 9 | 8 | 7 |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0x0) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | CPOL | CPHA | CLKDIV |  |  |  |  |  |  |  |

- Bit9: CPOL Sets the clock polarity:
  - 0: CPOL0
  - 1: CPOL1
- Bit8: CPHA Sets the clock phase:
  - 0: CPHA0
  - 1: CPHA1
- Bit\[7-0\]: CLKDIV Sets the clock div
  - clkdiv=\[0\],SPIMCLK=CLKPER
  - clkdiv=\[1,0xff\],SPIMCLK=clkper/\[clkdiv\*2\]

### SPI_CMD_SOT

- CMD Description: Sets the Chip Select (CS)

| 31 |  |  | 28 | 27 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 | 1 |  | 0 |
|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|:--:|:--:|
| CMD(0x1) |  |  |  | C |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | CS |  |

- Bit\[1-0\]: CS
  - 00: Select CSN0
  - 01: Select CSN1
  - 10: Select CSN2
  - 11: Select CSN3

### SPI_CMD_SEND_CMD

- CMD Description: Transmits up to 16bits of data sent in the command.

| 31 |  |  | 28 | 27 | 26 | 25 |  |  |  |  | 20 | 19 |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0x2) |  |  |  | QPI | LSB |  |  |  |  |  |  | SIZE |  |  |  | VALUE |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit27: QPI Sends the command using QuadSPI.
- Bit26: LSB Send the data starting LSB first.
- Bit\[19-16\]: SIZE Size in bits of the command ot send. The value written here is num bits-1.
- Bit\[15-0\]: VALUE The data to be send.

> MSB must always be at bit 15 also if SIZE is lower than 16.

### SPI_CMD_DUMMY

- CMD Description: Receives a number of dummy bits (not sent to the rx interface)

| 31 |  |  | 28 | 27 |  |  |  |  |  | 21 |  | 20 |  |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0x4) |  |  |  |  |  |  |  |  |  |  | CYCLES |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit\[20-16\]: CYCLES Number of dummy cycles to perform.

### SPI_CMD_WAIT

- CMD Description:

| 31 |  |  | 28 | 27 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 10 | 9 | 8 | 7 |  |  |  |  |  |  | 0 |
|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|
| CMD(0x5) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | TYPE |  | EVENT_ID_CYCLE_COUNT |  |  |  |  |  |  |  |

- Bit\[9-8\]: WAIT_TYPE Type of wait:
  - 00: wait a soc event selected by EVENT_ID
  - 01: wait CYCLE_COUNT cycles
  - 10: rfu
  - 11: rfu
- Bit\[7-0\]: EVENT_ID_CYCLE_COUNT External event id or Number of wait cycles.
  - 7 for Cycle count
  - 2 for Event ID

### SPI_CMD_TX_DATA

- CMD Description:

| 31 |  |  | 28 | 27 | 26 | 25 |  | 23 | 22 | 21 | 20 |  |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0x6) |  |  |  | QPI | LSB |  |  |  | PER_TRANSF |  | SIZE |  |  |  |  | NUM |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit27: QPI Sends the command using QuadSPI.
- Bit26: LSB Sends the data starting from LSB.
- Bit\[22-21\]: WORD_PER_TRANSF Number of words transferred from L2 at each transfer
  - 00: 1 word per transfer
  - 01: 2 words per transfer
  - 10: 4 words per transfer
- Bit\[20-16\]: WORD_SIZE Size in bits of each word sent. The value written here is num bits – 1.
- Bit\[15-0\]: WORD_NUM Number of words to send (Max 64K). The value written here is num words – 1.

### SPI_CMD_RX_DATA

- CMD Description:

| 31 |  |  | 28 | 27 | 26 | 25 |  | 23 | 22 | 21 | 20 |  |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0x7) |  |  |  | QPI | LSB |  |  |  | PER_TRANSF |  | SIZE |  |  |  |  | NUM |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit27: QPI Sends the command using QuadSPI.
- Bit26: LSB Sends the data starting from LSB.
- Bit\[22-21\]: WORD_PER_TRANSF Number of words transferred from L2 at each transfer
  - 00: 1 word per transfer
  - 01: 2 words per transfer
  - 10: 4 words per transfer
- Bit\[20-16\]: WORD_SIZE Size in bits of each word sent. The value written here is num bits – 1.
- Bit\[15-0\]: WORD_NUM Number of words to send (Max 64K). The value written here is num words – 1.

### SPI_CMD_RPT

- CMD Description:

| 31 |  |  | 28 | 27 |  |  |  |  |  |  |  |  |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0x8) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | RPT_CNT |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit\[15-0\]: RPT_CNT Number of repeat iterations(Max 64K).

### SPI_CMD_EOT

- CMD Description:

| 31 |  |  | 28 | 27 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 2 | 1 |  | 0 |  |  |
|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|:--:|:--:|:--:|:--:|
| CMD(0x9) |  |  |  | C |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | KEEEP |  | GEN |  |

- Bit1: CS_KEEP Kept CS Active after transaction:
  - 0: disable
  - 1: enable
- Bit0: EVENT_GEN Enable EOT event:
  - 0: disable
  - 1: enable

### SPI_CMD_PRT_END

- CMD Description:

| 31 |  |  | 28 | 27 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |  |
|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|----|
| CMD(0xA) |  |  |  | C |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

### SPI_CMD_RX_CHECK

- CMD Description:

| 31 |  |  | 28 | 27 | 26 | 25 | 24 | 23 |  |  | 20 | 19 |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0xB) |  |  |  | QPI | LSB | TYPE |  |  |  |  |  | SIZE |  |  |  |  | COMP_DATA |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit27: QPI Receives the command using QuadSPI.
- Bit26: LSB Receives the data starting from LSB.
- Bit\[25-24\]: CHECK_TYPE Select check to process:
  - 00: compare bit a bit
  - 01: compare only ones
  - 10: compare only zeros
- Bit\[19-16\]: STATUS_SIZE Size in bits of the word to read. The value written here is num bits – 1.
- Bit\[15-0\]: COMP_DATA Data to compare. Max 16bits.

### SPI_CMD_FULL_DUPL

- CMD Description:

| 31 |  |  | 28 | 27 | 26 | 25 |  | 23 | 22 | 21 | 20 |  |  |  | 16 | 15 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 0 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CMD(0xC) |  |  |  |  | LSB |  |  |  | PER_TRANSF |  | WORD_SIZE |  |  |  |  |  | DATA_SIZE |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit26: LSB Receives the data starting from LSB
- Bit\[22-21\]: WORD_PER_TRANSF Number of words transferred from L2 at each transfer:
  - 00: 1 word per transfer
  - 01: 2 words per transfer
  - 10: 4 words per transfer
- Bit\[20-16\]: WORD \_SIZE S Size in bits of each word in the transaction. The value written here is num bits – 1.
- Bit\[15-0\]: DATA_SIZE Number of bits to send (Max 64Kbits). The value written here is num bits – 1.

## SPIM Registers

| Addresses | SPIX Register addresses |  |  |  |  |  |
|---|---|---|---|---|---|---|
| Register Name | Offset | Size | Type | Access | Default | Description |
| SPIM_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000 | RX transfer address of associated buffer |
| SPIM_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000 | RX transfer size of buffer |
| SPIM_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000000 | RX transfer configuration |
| SPIM_TX_SADDR | 0x0010 | 32 | Config | R/W | 0x00000000 | TX transfer address of associated buffer |
| SPIM_TX_SIZE | 0x0014 | 32 | Config | R/W | 0x00000000 | TX transfer size of buffer |
| SPIM_TX_CFG | 0x0018 | 32 | Config | R/W | 0x00000000 | TX transfer configuration |
| SPIM_CMD_SADDR | 0x0020 | 32 | Config | R/W | 0x00000000 | CMD transfer address of<br>associated buffer |
| SPIM_CMD_SIZE | 0x0024 | 32 | Config | R/W | 0x00000000 | CMD transfer size of buffer |
| SPIM_CMD_CFG | 0x0028 | 32 | Config | R/W | 0x00000000 | CMD transfer configuration |

### SPIM_RX_SADDR

- Description: RX transfer address of associated buffer.
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: RX_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### SPIM_RX_SIZE

- Description: RX transfer size of buffer.
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |   19    | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|
|         |     |     |     |     |     |     |     |     |     |     |     | RX-SIZE |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |    3    |  2  |  1  |  0  |
| RX_SIZE |     |     |     |     |     |     |     |     |     |     |     |         |     |     |     |

- Bit\[19-0\]: RX_SIZE (R/W) Buffer size in bytes. (1MBytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### SPIM_RX_CFG

- Description: RX transfer configuration.
- Address Offset: 0x0008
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
- Bit 0 CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### SPIM_TX_SADDR

- Description: TX transfer address of associated buffer.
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

### SPIM_TX_SIZE

- Description: TX transfer size of buffer.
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

### SPIM_TX_CFG

- Description: TX transfer configuration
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

### SPIM_CMD_SADDR

- Description: CMD transfer address of associated buffer.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| CMD_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| CMD_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: CMD_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### SPIM_CMD_SIZE

- Description: CMD transfer size of buffer
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |    19    | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|
|          |     |     |     |     |     |     |     |     |     |     |     | CMD-SIZE |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |    3     |  2  |  1  |  0  |
| CMD_SIZE |     |     |     |     |     |     |     |     |     |     |     |          |     |     |     |

- Bit\[19-0\]: CMD_SIZE (R/W) Buffer size in bytes. (1MBytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### SPIM_CMD_CFG

- Description: CMD transfer configuration
- Address Offset: 0x0008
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
  - `10` (const): +4 (32 bits)
- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.
