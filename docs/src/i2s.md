# Inter-IC Sound (I2S)

## I2S Introduction

| Model Name |  Addresses  | NVIC IRQn | Description            |
|:----------:|:-----------:|:---------:|:-----------------------|
|    I2S     | 0x5010 E000 |  116~119  | I2S Register addresses |

## I2S Main Features

- DMA read or send data
- 2 channel RX/TX
- DMA buffer address pointer supports 8/16/32bit, 32bit(default)
- Master/ Slave/ PDM module
- Master/ Slave both channels
- how many bits per word
- how many words for each I2S phase
- master and slave clock divider
- Selects clock source

## I2S Interrupts

- The I2S module supports 2 interrupts:
  - s_rx_ch_events: DMA RX channel receives data full
  - s_tx_ch_events: DMA TX channel finish sending data
- I2S interrupts IRQn table:

|     | s_rx_ch_events | s_tx_ch_events |  /  |  /  |
|:---:|:--------------:|:--------------:|:---:|:---:|
| I2S |      116       |      117       | 118 | 119 |

## I2S Registers

| Addresses | 0x5010 E000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| I2S_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000 | RX Channel 0 transfer address of associated buffer |
| I2S \_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000 | RX Channel 0 transfer size of buffer |
| I2S \_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000000 | RX Channel 0 transfer configuration |
| I2S \_TX_SADDR | 0x0010 | 32 | Config | R/W | 0x00000000 | TX Channel transfer address of associated buffer |
| I2S \_TX_SIZE | 0x0014 | 32 | Config | R/W | 0x00000000 | TX Channel transfer size of buffer |
| I2S \_TX_CFG | 0x0018 | 32 | Config | R/W | 0x00000000 | TX Channel transfer configuration |
| I2S_CLKCFG_SETUP | 0x0020 | 32 | Config | R/W | 0x00000000 | Clock configuration for both master, slave and pdm |
| I2S_SLV_SETUP | 0x0024 | 32 | Config | R/W | 0x00000000 | Configuration of I2S slave |
| I2S_MST_SETUP | 0x0028 | 32 | Config | R/W | 0x00000000 | Configuration of I2S master |
| I2S_PDM_SETUP | 0x002C | 32 | Config | R/W | 0x00000000 | Configuration of PDM module |

### I2S_RX_SADDR

- Description: RX transfer address of associated buffer.
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: RX_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### I2S_RX_SIZE

- Description: RX transfer size of buffer.
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| RX_SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: RX_SIZE (R/W) Buffer size in bytes. (128K Bytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### I2S_RX_CFG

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
- Bit0: CONTINOUS (R/W) Channel continuous mode:
  - 0: disable
  - 1: enable

> At the end of the buffer the uDMA reloads the address and size and starts a new transfer.

### I2S_TX_SADDR

- Description: TX transfer address of associated buffer.
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: TX_SADDR (R/W) Configure pointer to memory buffer:
  - Read: value of the pointer until transfer is over. Else returns 0
  - Write: set Address Pointer to memory buffer start address

### I2S_TX_SIZE

- Description: TX transfer size of buffer.
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TX_SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: TX_SIZE (R/W) Buffer size in bytes. (128K Bytes maximum)
  - Read: buffer size left
  - Write: set buffer size

### I2S_TX_CFG

- Description: TX transfer configuration.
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

### I2S_CLKCFG_SETUP

- Description: Clock configuration for both master, slave and pdm.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| MASTER_NUM | MASTER_EXT | SLAVE_NUM | SLAVE_EXT |  | PDM_CLK_EN | MASTER_CLK_EN | SLAVE_CLK_EN | COMMON_CLK_DIV |  |  |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| SLAVE_CLK_DIV |  |  |  |  |  |  |  | MASTER_CLK_DIV |  |  |  |  |  |  |  |

- Bit31: MASTER_NUM (R/W) Selects master clock source (either ext or generated):
  - 0: selects master
  - 1: selects slave
- Bit30: MASTER_EXT (R/W) When set uses external clock for master
- Bit29: SLAVE_NUM (R/W) Selects slave clock source (either ext or generated):
  - 0: selects master
  - 1: selects slave
- Bit28: SLAVE_EXT (R/W) When set uses external clock for slave
- Bit26: PDM_CLK_EN (R/W) When enabled slave output clock is taken from PDM module
- Bit25: MASTER_CLK_EN (R/W) Enables Master clock
- Bit24: SLAVE_CLK_EN (R/W) Enables Slave clock
- Bit\[23-16\]: COMMON_CLK_DIV (R/W) MSBs of both master and slave clock divider
- Bit\[15-8\]: SLAVE_CLK_DIV (R/W) LSB of slave clock divider
- Bit\[7-0\]: MASTER_CLK_DIV (R/W) LSB of master clock divider

> *I2s_clk = clkper/2\*(div+1)*

### I2S_SLV_SETUP

- Description: Configuration of I2S slave.
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| SLAVE_EN |  |  |  |  |  |  |  |  |  |  |  |  |  | SLAVE_2CH | SLAVE_LSB |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|  |  |  | SLAVE_BITS |  |  |  |  |  |  |  |  |  | SLAVE_WORDS |  |  |

- Bi31: SLAVE_EN (R/W) Enables the Slave
- Bit17: SLAVE_2CH (R/W) Enables both channels
- Bit16: SLAVE_LSB (R/W) Enables LSB shifting
- Bit\[12-8\]: SLAVE_BITS (R/W) Sets how many bits per word
- Bit\[2-0\]: SLAVE_WORDS (R/W) Sets how many words for each I2S phase

### I2S_MST_SETUP

- Description: Configuration of I2S master.
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| MASTER_EN |  |  |  |  |  |  |  |  |  |  |  |  |  | MASTER_2CH | MASTER_LSB |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|  |  |  | MASTER_BITS |  |  |  |  |  |  |  |  |  | MASTER_WORDS |  |  |

- Bit31: MASTER_EN (R/W) Enables the Master
- Bit17: MASTER_2CH (R/W) Enables both channels
- Bit16: MASTER_LSB (R/W) Enables LSB shifting
- Bit\[12-8\]: MASTER_BITS (R/W) Sets how many bits per word
- Bit\[2-0\]: MASTER_WORDS (R/W) Sets how many words for each I2S phase

### I2S_PDM_SETUP

- Description: Configuration of PDM module.
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  |       28       | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  |    18     | 17  | 16  |
|:---:|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---------:|:---:|:---:|
|     |     |     | PDM_DECIMATION |     |     |     |     |     |     |     |     |     | PDM_SHIFT |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[12-3\]: PDM_DECIMATION (R/W) Sets the decimation ratio of the filter
- Bit\[2-0\]: PDM_SHIFT (R/W) Shifts the output of the filter
