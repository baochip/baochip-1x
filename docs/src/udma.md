# uDMA

## uDMA Introduction

μDMA, Micro Direct Memory Access

![uDMA block diagram: AMBA bus matrix and IFRAM0 connected to uDMA, which fans out to SPIS, SPIM, UART, Smart Card IF, IIC, IIS, Cam IF, and SD Host](images/udma-block-diagram.png)

- Model address

| Addresses  | 0x5010 0000 |         |           |
|:----------:|:-----------:|:-------:|:---------:|
| Model Name |   Offset    | Peri_ID | NVIC IRQn |
|    uDMA    |   0x00000   |         |           |
|   UART0    |   0x01000   |    0    |   64~67   |
|   UART1    |   0x02000   |    1    |   68~71   |
|   UART2    |   0x03000   |    2    |   72~75   |
|   UART3    |   0x04000   |    3    |   76~79   |
|    SPI0    |   0x05000   |    4    |   80~83   |
|    SPI1    |   0x06000   |    5    |   84~87   |
|    SPI2    |   0x07000   |    6    |   88~91   |
|    SPI3    |   0x08000   |    7    |   92~95   |
|    I2C0    |   0x09000   |    8    |   96~99   |
|    I2C1    |   0x0A000   |    9    |  100~103  |
|    I2C2    |   0x0B000   |   10    |  104~107  |
|    I2C3    |   0x0C000   |   11    |  108~111  |
|    SDIO    |   0x0D000   |   12    |  112~115  |
|    I2S     |   0x0E000   |   13    |  116~119  |
|   CAMIF    |   0x0F000   |   14    |    120    |
|   FILTER   |   0x10000   |   15    |  124~127  |
|    SCIF    |   0x11000   |   16    |  128~131  |
|   SPIS0    |   0x12000   |   17    |  132~135  |
|   SPIS1    |   0x13000   |   18    |  136~139  |
|    ADC     |   0x14000   |   19    |    121    |

- FIFO Size

|        | RX FIFO(byte) | TX FIFO(byte) | CMD FIFO(byte) |
|:------:|:-------------:|:-------------:|:--------------:|
|  UART  |  4(4\*8bit)   |  4(4\*8bit)   |       /        |
|  SPIM  | 32(8\*32bit)  | 32(8\*32bit)  |  8(2\*32bit)   |
|  I2C   | 16(4\*32bit)  |  8(2\*32bit)  |  8(2\*32bit)   |
|  SPIS  |  4(4\*8bit)   |  2(2\*8bit)   |       /        |
|  SDIO  | 16(4\*32bit)  | 16(4\*32bit)  |       /        |
| CAMERA | 16(4\*32bit)  |       /       |       /        |

## uDMA Main Features

- uDMA has 3 channels (TX, RX, CMD).
- Each channel has 3 main registers (address, size, configuration)
- Interrupt will be generated when each channel completes transferring.
- EOT Interrupt will be generated when 2 channels combine to complete a transmission. It exists in the I2C, SPIM, SDIO module.
- Each channel configuration major parameter:
  - PENDING(r): pending in queue status flag
  - EN(w): channel enable and start transfer, also to queue a transfer
  - CONTINOUS(w): channel continuous mode
  - DATASIZE (R/W): channel transfer size used to increment uDMA buffer address pointer, it exists in the SPIM,SDIO,I2S module.

## uDMA Registers

| Addresses | 0x5010 0000　 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| CTRL_CFG_CG | 0x0000 | 32 | Config | R/W | 0x00000000 | uDMA peripherals clock gate configuration |
| CTRL_CFG_EVENT | 0x0004 | 32 | Config | R/W | 0x00000000 | uDMA peripherals external event configuration |
| CTRL_CFG_RST | 0x0008 | 32 | Config | R/W | 0x00000000 | uDMA peripherals reset trigger |

### CTRL_CFG_CG

- Description: uDMA peripherals clock gate configuration
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|  31   | 30  | 29  |  28  |  27  |  26  |  25  |  24  |  23   |  22   |  21   |  20   |  19   |  18   |  17   |  16   |
|:-----:|:---:|:---:|:----:|:----:|:----:|:----:|:----:|:-----:|:-----:|:-----:|:-----:|:-----:|:-----:|:-----:|:-----:|
| 　　  |     |     |      |      |      |      |      |       |       |       |       |  ADC  | SPIS1 | SPIS0 | SCIF  |
|  15   | 14  | 13  |  12  |  11  |  10  |  9   |  8   |   7   |   6   |   5   |   4   |   3   |   2   |   1   |   0   |
| Filer | Cam | I2S | SDIO | I2C3 | I2C2 | I2C1 | I2C0 | SPIM3 | SPIM2 | SPIM1 | SPIM0 | UART3 | UART2 | UART1 | UART0 |

- Bit0: UART0 (R/W) Clock gate configuration for UART0
- Bit1: UART1 (R/W) Clock gate configuration for UART1
- Bit2: UART2 (R/W) Clock gate configuration for UART2
- Bit3: UART3 (R/W) Clock gate configuration for UART3
- Bit4: SPIM0 (R/W) Clock gate configuration for SPIM0
- Bit5: SPIM1 (R/W) Clock gate configuration for SPIM1
- Bit6: SPIM2 (R/W) Clock gate configuration for SPIM2
- Bit7: SPIM3 (R/W) Clock gate configuration for SPIM3
- Bit8: IIC0 (R/W) Clock gate configuration for IIC0
- Bit9: IIC1 (R/W) Clock gate configuration for IIC1
- Bit10: IIC2 (R/W) Clock gate configuration for IIC2
- Bit11: IIC3 (R/W) Clock gate configuration for IIC3
- Bit12: SDIO (R/W) Clock gate configuration for SDIO
- Bit13: IIS (R/W) Clock gate configuration for IIS
- Bit14: CAMIF (R/W) Clock gate configuration for CAMIF
- Bit15: FILTER (R/W) Clock gate configuration for FILTER
- Bit16: SCIF (R/W) Clock gate configuration for SCIF
- Bit17: SPIS0 (R/W) Clock gate configuration for SPIS0
- Bit18: SPIS1 (R/W) Clock gate configuration for SPIS1
- Bit19: ADC (R/W) Clock gate configuration for ADC

### CTRL_CFG_EVENT

- Description: uDMA peripherals external event configuration
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| CMP_EVT3 |     |     |     |     |     |     |     | CMP_EVT2 |     |     |     |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |    7     |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| CMP_EVT1 |     |     |     |     |     |     |     | CMP_EVT0 |     |     |     |     |     |     |     |

- Bit\[31-24\]: CMP_EVT3 (R/W) Forward event with ID matching CMP_EVT3 to peripherals as event3
- Bit\[23-16\]: CMP_EVT2 (R/W) Forward event with ID matching CMP_EVT2 to peripherals as event2
- Bit\[15-8\]: CMP_EVT1 (R/W) Forward event with ID matching CMP_EVT1 to peripherals as event1
- Bit\[7-0\]: CMP_EVT0 (R/W) Forward event with ID matching CMP_EVT0 to peripherals as event0
- Note:
  - Setup evc module → ifeven (0x40044040~0x4004405C), to enable the events for ifsub (from 256 global events).
  - In udma.ctrl.CFG_EVT, set the each of the 4 items with the 8bit event ID (the 256 global events).
  - The 4 selected trigger event will be sent to SPIM/I2C.

### CTRL_CFG_RESET

- Description: uDMA peripherals reset trigger
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31    | 30  | 29  | 28   | 27   | 26   | 25   | 24   | 23    | 22    | 21    | 20    | 19    | 18    | 17    | 16    |
|-------|-----|-----|------|------|------|------|------|-------|-------|-------|-------|-------|-------|-------|-------|
| 　　  |     |     |      |      |      |      |      |       |       |       |       | ADC   | SPIS1 | SPIS0 | SCIF  |
| 15    | 14  | 13  | 12   | 11   | 10   | 9    | 8    | 7     | 6     | 5     | 4     | 3     | 2     | 1     | 0     |
| Filer | Cam | I2S | SDIO | I2C3 | I2C2 | I2C1 | I2C0 | SPIM3 | SPIM2 | SPIM1 | SPIM0 | UART3 | UART2 | UART1 | UART0 |

- Bit0: UART0 (W) Reset configuration for UART0
- Bit1: UART1 (W) Reset configuration for UART1
- Bit2: UART2 (W) Reset configuration for UART2
- Bit3: UART3 (W) Reset configuration for UART3
- Bit4: SPIM0 (W) Reset configuration for SPIM0
- Bit5: SPIM1 (W) Reset configuration for SPIM1
- Bit6: SPIM2 (W) Reset configuration for SPIM2
- Bit7: SPIM3 (W) Reset configuration for SPIM3
- Bit8: IIC0 (W) Reset configuration for IIC0
- Bit9: IIC1 (W) Reset configuration for IIC1
- Bit10: IIC2 (W) Reset configuration for IIC2
- Bit11: IIC3 (W) Reset configuration for IIC3
- Bit12: SDIO (W) Reset configuration for SDIO
- Bit13: IIS (W) Reset configuration for IIS
- Bit14: CAMIF (W) Reset configuration for CAMIF
- Bit15: FILTER (W) Reset configuration for FILTER
- Bit16: SCIF (W) Reset configuration for SCIF
- Bit17: SPIS0 (W) Reset configuration for SPIS0
- Bit18: SPIS1 (W) Reset configuration for SPIS1
- Bit19: ADC (W) Reset configuration for ADC
