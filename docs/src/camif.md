# Camera Interface (CAMIF)

## CAMIF Introduction

## CAMIF Main Features

## CAMIF Interrupts

- The CAMIF module supports 1 interrupt:
  - s_rx_ch_events: DMA RX channel receives data full
  - NVIC IRQn: 120

## CAMIF Registers

| Addresses | 0x5010 F000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| CAM_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000 | RX transfer address of associated buffer |
| CAM \_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000 | RX transfer size of buffer |
| CAM \_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000000 | RX transfer configuration |
| CAM_CFG_GLOB | 0x0010 | 32 | Config | R/W | 0x00000000 | Global configuration register |
| CAM_CFG_LL | 0x0014 | 32 | Config | R/W | 0x00000000 | Lower Left corner configuration register |
| CAM_CFG_UR | 0x0018 | 32 | Config | R/W | 0x00000000 | Upper Right corner configuration register |
| CAM_CFG_SIZE | 0x001C | 32 | Config | R/W | 0x00000000 | Horizontal Resolution configuration register |
| CAM_CFG_FILTER | 0x0020 | 32 | Config | R/W | 0x00000000 | RGB coefficients configuration register |
| CAM_VSYNC_POLARITY | 0x0024 | 32 | Config | R/W | 0x00000000 | VSYNC Polarity register |

### CAM_RX_SADDR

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

### CAM_RX_SIZE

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

### CAM_RX_CFG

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

### CAM_CFG_GLOB

- Description: Global configuration register.
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| EN |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|  | SHIFT |  |  |  | FORMAT |  |  | FRAMESLICE_EN | FRAMEDROP_VAL |  |  |  |  |  | FRAMEDROP_EN |

- Bit31: EN (R/W) Enable data rx from camera interface. The enable/disable happens only at the start of a frame.
  - 0: disable
  - 1: enable
- Bit\[14-11\]: SHIFT (R/W) Right shift of final pixel value (DivFactor)

> NOTE: not used if FORMAT = BYPASS

- Bit\[10-8\]: FORMAT (R/W) Input frame format:
  - 000: RGB565
  - 001: RGB555
  - 010: RGB444
  - 100: BYPASS_LITEND
  - 101: BYPASS_BIGEND
- Bit7: FRAMESLICE_EN (R/W) Input frame slicing:
  - 0: disable
  - 1: enable
- Bit\[6-1\]: FRAMEDROP_VAL (R/W) Sets how many frames should be dropped after each received.
- Bit0: FRAMEDROP_EN (R/W) Frame dropping:
  - 0: disable
  - 1: enable

### CAM_CFG_LL

- Description: Lower Left corner configuration register.
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

|       31       | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| FRAMESLICE_LLY |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|       15       | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| FRAMESLICE_LLX |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-16\]: FRAMESLICE_LLY (R/W) Y coordinate of lower left corner of slice
- Bit\[15-0\]: FRAMESLICE_LLX (R/W) X coordinate of lower left corner of slice

### CAM_CFG_UR

- Description: Upper Right corner configuration register.
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

|       31       | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| FRAMESLICE_URY |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|       15       | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| FRAMESLICE_URX |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-16\]: FRAMESLICE_URY (R/W) Y coordinate of upper right corner of slice
- Bit\[15-0\]: FRAMESLICE_URX (R/W) X coordinate of upper right corner of slice

### CAM_CFG_SIZE

- Description: Horizontal Resolution configuration register.
- Address Offset: 0x001C
- Reset Value: 0x0000 0000

|   31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| ROWLEN |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|   15   | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
|        |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-16\]: ROWLEN (R/W) Horizontal Resolution. It is used for slice mode. Value set into the bitfield must be equal to (rowlen-1).

### CAM_CFG_FILTER

- Description: RGB coefficients configuration register.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|         |     |     |     |     |     |     |     | R_COEFF |     |     |     |     |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |    7    |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| G_COEFF |     |     |     |     |     |     |     | B_COEFF |     |     |     |     |     |     |     |

- Bit\[13-16\]: R_COEFF (R/W) Coefficient that multiplies the R component

> NOTE: not used if FORMAT == BYPASS

- Bit\[15-8\]: G_COEFF (R/W) Coefficient that multiplies the G component

> NOTE: not used if FORMAT == BYPASS

- Bit\[7-0\]: B_COEFF (R/W) Coefficient that multiplies the B component

> NOTE: not used if FORMAT == BYPASS

### CAM_VSYNC_POLARITY

- Description: VSYNC Polarity register.
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  |  16   |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | VSYNC |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: VSYNC_POLARITY (R/W) Set vsync polarity of CPI
  - 0: Active 0
  - 1: Active 1
