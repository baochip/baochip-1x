# DUART

## DUART Introduction

- The Uart port is for Debug, it only can send data. 8 characters bit length. The baud rate can reach 1Mbps.

## DUART Registers

|   Addresses   | 0x4004 2000 |      |      |        |            |                         |
|:-------------:|:-----------:|:----:|:----:|:------:|:----------:|:-----------------------:|
| Register Name |   Offset    | Size | Type | Access |  Default   |       Description       |
| DUART_TXDATA  |   0x0000    |  32  |  CR  |  R/W   | 0x00000000 |         TX data         |
|  DUART_TXEN   |   0x0004    |  32  |  CR  |  R/W   | 0x00000001 |        TX enable         |
|  DUART_BUSY   |   0x0008    |  32  |  SR  |   R    | 0x00000000 |     TX busy status      |
|   DUART_ETU   |   0x000C    |  32  |  CR  |  R/W   | 0x00000020 | TX ETU, based on clksys |

### DUART_TXDATA

- Description: TX data control register
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 　TX DATA |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15     | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
|  TX DATA  |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit \[31:0\]: TX DATA

### DUART_TXEN

- Description: TX data enable control register
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | en  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit 0: TX enable

### DUART_BUSY

- Description: busy stratus register
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | busy |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit 0: busy status

### DUART_ETU

- Description: TX ETU control register
- Address Offset: 0x000C
- Reset Value: 0x0000 0020

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 　TX ETU |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
|  TX ETU  |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit \[31:0\]: value of tx ETU, based on clksys

> If use 32MHZ OCS clk, set the value 0x20, then baud rate can reach 1Mbps.
