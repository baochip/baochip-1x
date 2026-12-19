# Embedded SRAM

## SRAM Introduction

The Baochip-1x features different kinds of embedded SRAM IPs.

![Baochip-1x SRAM design diagram](images/sram-design-diagram.png)

**Baochip-1x SRAM Design Diagram**

This chapter focuses on the SW related SRAM IPs. The SRAMs can be divided into four groups as below.

1.  **Inside CM7 CORE** (fused off on Baochip-1x)
- ICACHE SRAM
- total 16Kbyte RAM
- split into 2 blocks
- work at 700MHz max(fclk), core internal bus
- two sets of trimmings for 0.95V/0.8V, configurable by register
- DCACHE SRAM
- total 16Kbyte RAM
- split into 8 blocks
- work at 700MHz max(fclk), core internal bus
- reuse the two sets of trimmings of ICACHE
- ITCM SRAM
- total 256Kbyte RAM
- split into 8 blocks
- work at 700MHz max(fclk), core internal bus
- mapped at address 0x0000 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- support fast mode to bypass parity function, configurable by register
- support read/write at CPU clock speed with 0/1/2/3 wait states, configurable by register
- DTCM SRAM
- total 64Kbyte RAM
- split into 2 blocks
- work at 700MHz max(fclk), core internal bus
- mapped at address 0x2000 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- support fast mode to bypass parity function, configurable by register
- support read/write at CPU clock speed with 0/1/2/3 wait states, configurable by register
2.  **Outside COREs**
- SRAM0
- total 1024Kbyte RAM
- split into 4 blocks
- work at 400MHz max(aclk), AXI bus
- mapped at address 0x6100 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- support read/write at AXI clock speed with 0/1/2/3 wait states, configurable by register
- SRAM1
- total 1024Kbyte RAM
- split into 16 blocks
- work at 400MHz max(aclk), AXI bus
- mapped at address 0x6110 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- support read/write at AXI clock speed with 0/1/2/3 wait states, configurable by register
- ***BIO-BDMA RAM***
- total 16Kbyte data RAM
- split into 4 blocks, each 4Kbyte
- RAM0 can be accessed as FIFO0, mapped at address 0x5012 5000
- RAM1 can be accessed as FIFO1, mapped at address 0x5012 6000
- RAM2 can be accessed as FIFO2, mapped at address 0x5012 7000
- RAM3 can be accessed as FIFO3, mapped at address 0x5012 8000
- ***read FIFOs by bio-bdma controller internally at 700MHz max.***
- ***write FIFOs at 200MHz max(aclk), AHB bus***
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- IFRAM0
- total 128Kbyte data RAM
- work at 100MHz max(iclk), AHB bus
- mapped at address 0x5000 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- IFRAM1
- total 128Kbyte data RAM
- work at 100MHz max(iclk), AHB bus
- mapped at address 0x5002 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- SCERAM
- total 10Kbyte data RAM
- work at 200MHz max, AHB bus
- mapped at address 0x4002 0000
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- AORAM
- total 8Kbyte data RAM
- split into 2 blocks
- work at 32MHz max, APB bus
- mapped at address 0x5030 0000
- all trimmings are hard-coded fixed at 0.8V working condition
1.  **Inside Vex CORE (RISC-V related, Not explicitly addressable)**
- VEXSYS RAM0
- total 24Kbyte data RAM
- split into 6 blocks
- work at 350MHz max, core internal bus
- two sets of trimmings for 0.95V/0.8V, configurable by register
- VEXSYS RAM1
- total 16Kbyte data RAM
- split into 4 blocks
- work at 350MHz max, core internal bus
- reuse the two sets of trimmings of VEXSYS RAM0
- VEXSYS RAM2
- total 3Kbyte data RAM
- split into 8 blocks
- work at 350MHz max, core internal bus
- reuse the two sets of trimmings of VEXSYS RAM0
1.  **Inside Function Modules (SW Invisible)**
- HASHRAM
- total 3Kbyte data RAM
- work at 200MHz, sce internal bus
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- AESRAM
- total 1Kbyte data RAM
- work at 200MHz, sce internal bus
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- ***PKERAM***
- total 8Kbyte data RAM
- work at 200MHz, sce internal bus
- **work at 300MHz max, pke internal algorithm calculation use**
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- ALURAM
- total 6Kbyte data RAM
- work at 200MHz, sce internal bus
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- MIMMDPRAM
- total 2Kbyte data RAM
- work at 200MHz, sce internal bus
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- QFCRAM
- FIFO SRAM
  - fifo128x32bit (tx_fifo)
  - fifo128x32bit (rx_fifo)
  - fifo32x19bit (cmd_fifo)
- work at QFC interface clock
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- USBRAM
- FIFO SRAM
  - udcmem_1088x64bit (share_mem)
  - udcmem_1088x64bit (odb_mem)
  - udcmem_256x64bit (idb_mem)
- work at USB interface clock
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register
- RRCRAM
- access control configuration internal buffer
- work at 400MHz clock max
- support all different sets of possible trimmings for 0.95V/0.8V, configurable by register

## SRAM Wait-Cycle Mechanism

The SRAM wait-cycle is used to modify the memory read access timing.

The frequency can be set as below definition:

| wait-cycle | SRAM frequency        |
|:----------:|:---------------------|
|     0      | = f <sub>bus</sub>   |
|     1      | = f <sub>bus</sub>/2 |
|     2      | = f <sub>bus</sub>/3 |
|     3      | = f <sub>bus</sub>/4 |

Take one example, ITCM SRAM is located on core bus, with f <sub>bus</sub> = 700MHz max.

- Wait cycle=0 means the ITCM SRAM speed is 700M
- Wait cycle=1 means the ITCM SRAM speed is 400M
- Wait cycle=2 means the ITCM SRAM speed is 266M
- Wait cycle=3 means the ITCM SRAM speed is 200M

**fclk** means CORE internal bus clock, 700MHz max

**aclk** means AXI bus clock, 350MHz max

**iclk** means Interface AHB bus clock, 87.5MHz max

## SRAM Registers

| Register Name | Address | Size | Type | Access | Default | Description |
|:---|:--:|:--:|:--:|:--:|:--:|:---|
| SRAM_CACHE | 0x4001 4000 | 32 | Config | R/W | 0x00000004 | cm7 cache ram trimming value |
| SRAM_ITCM | 0x4001 4004 | 32 | Config | R/W | 0x00000004 | itcm ram configuration |
| SRAM_DTCM | 0x4001 4008 | 32 | Config | R/W | 0x00000004 | dtcm ram configuration |
| SRAM_SRAM0 | 0x4001 400C | 32 | Config | R/W | 0x00000002 | sram0 configuration |
| SRAM_SRAM1 | 0x4001 4010 | 32 | Config | R/W | 0x00000004 | sram1 configuration |
| SRAM_VEXRAM | 0x4001 4014 | 32 | Config | R/W | 0x00000003 | vex ram trimming value |
| SRAM_BANKERR | 0x4001 4020 | 32 | Config | R/W | 0x00000000 | sram data error flag |
| SRAM_TRMCR | 0x4004 5000 | 32 | Config | R/W | 0x00000000 | sram ip ID select and trimming value |
| SRAM_TRMSR | 0x4004 5004 | 32 | Status | R | 0x00000000 | sram ip trimming status |
| SRAM_TRMAR | 0x4004 5008 | 32 | Config | W | 0x00000000 | sram ip trimming set AR |

### SRAM_CACHE

- Description: Cache configuration register
- Address Offset: 0x4001 4000
- Reset Value: 0x0000 0004

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     | ema |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2:0\]: trimming value of ema\[2:0\], for both ICACHE and DCACHE SRAM.
- **ONLY two valid values:**
  - 3’b100 (0.8V, default value)
  - 3’b011 (0.95V)
- internal sram trim definition**:**
  - 0.8V, ema=3’b100, wabl=1’b1, wablm=2’b01
  - 0.95V, ema=3’b011, wabl=1’b0, wablm=2’b00

### SRAM_ITCM

- Description: ITCM configuration register
- Address Offset: 0x4001 4004
- Reset Value: 0x0000 0004

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |   20    | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     | waitcyc |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: fast mode. =1 means enable fast mode to bypass verify logic to reduce data path delay. It is used to optimize the timing issue.
- Bit\[2:1\]:reserved for future.
- Bit\[4:3\]: wait cycle, it means the cycle that the ram read the dataout

> 00: ramspeed= aclk
>
> 01: ramspeed= aclk /2
>
> 02: ramspeed= aclk /3
>
> 03: ramspeed= aclk /4

### SRAM_DTCM

- Description: DTCM configuration register
- Address Offset: 0x4001 4008
- Reset Value: 0x0000 0004

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |   20    | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     | waitcyc |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: fast mode. =1 means enable fast mode to bypass verify logic to reduce data path delay. It is used to optimize the timing issue.
- Bit\[2:1\]:reserved for future.
- Bit\[4:3\]: wait cycle, it means the cycle that the ram read the dataout

> 00: ramspeed= aclk
>
> 01: ramspeed= aclk /2
>
> 02: ramspeed= aclk /3
>
> 03: ramspeed= aclk /4

### SRAM_SRAM0

- Description: SRAM0 configuration register
- Address Offset: 0x4001 400C
- Reset Value: 0x0000 0002

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |   20    | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     | waitcyc |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: fast mode. =1 means enable fast mode to bypass verify logic to reduce data path delay. It is used to optimize the timing issue.
- Bit\[2:1\]:reserved for future.
- Bit\[4:3\]: wait cycle, it means the cycle that the ram read the dataout

> 00: ramspeed= aclk
>
> 01: ramspeed= aclk /2
>
> 02: ramspeed= aclk /3
>
> 03: ramspeed= aclk /4

### SRAM_SRAM1

- Description: SRAM1 configuration register
- Address Offset: 0x4001 4010
- Reset Value: 0x0000 0004

| 31  | 30  | 29  | 28  | 27  | 26  | 25  |     | 24  | 23  | 22  | 21  |   20    | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     | waitcyc |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: fast mode. =1 means enable fast mode to bypass verify logic to reduce data path delay. It is used to optimize the timing issue.
- Bit\[2:1\]:reserved for future.
- Bit\[4:3\]: wait cycle, it means the cycle that the ram read the dataout

> 00: ramspeed= aclk
>
> 01: ramspeed= aclk /2
>
> 02: ramspeed= aclk /3
>
> 03: ramspeed= aclk /4

### SRAM_VEXRAM

- Description: VEXRAM configuration register
- Address Offset: 0x4001 4014
- Reset Value: 0x0000 0003

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     | ema |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2:0\]: trimming value of ema\[2:0\]
- **ONLY two valid values:**
  - 3’b011 (0.8V, default value)
  - 3’b001 (0.95V)
- internal sram trim definition**:**
  - 0.8V, emaa= 3’b011, emab=3’b100, wablm=1’b0
  - 0.95V, emaa= 3’b001, emab=3’b010, wablm=1’b0

### SRAM_BANKERR

- Description: SRAM0/1 Read/Write error flag register
- Address Offset: 0x4001 4020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: sram0 parity error:

> =1 means error happened during read data check

- Bit\[1\]: sram0 verify error:

> =1 means error happened during write data check

- Bit\[2\]: sram1 parity error:

> =1 means error happened during read data check

- Bit\[3\]: sram1 verify error:

> =1 means error happened during write data check

### SRAM_TRMCR

- Description: SRAM IP Trimming configuration register
- Address Offset: 0x4004 5000
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
|  |  |  |  |  |  |  |  | sramtrm_sel\[7:0\] |  |  |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| sramtrm_data\[15:0\] |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

- Bit\[15:0\]: sram trimming write data.
- \[15:13\] **ema/emaa** settings for selected SRAM
- \[12:10\] **emab** settings for selected SRAM
- \[9:8\] **emaw** settings for selected SRAM
- \[7\] **emas** settings for selected SRAM
- \[6\] **wabl** settings for selected SRAM
- \[5:3\] **wablm** settings for selected SRAM
- \[2\] **rawl** settings for selected SRAM
- \[1:0\] **rawlm** settings for selected SRAM
- Bit\[23:16\]: sram trimming selection ID\[7:0\]

> The ID mapping is as follows:

| ID Sel | SRAM IPs | 0.8V default | 0.95V default |
|---|---|---|---|
| 8’h00 | ram32kx72 | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b000, 1'b1, 2'b01} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} |
| 8’h01 | ram8kx72 | {3'b100,3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h06 | dtcm8kx36 | {3'b100,3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h07 | itcm16kx18 | {3'b100,3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h08 | ifram32kx36 | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b001, 1'b1, 2'b11} | {3'b010, 3'b000, 2'b00, 1'b0, 1'b1, 3'b000, 1'b1, 2'b01} |
| 8’h09 | sce_sceram_10k | {3'b100,3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h0a | sce_hashram_3k | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b001, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} |
| 8’h0b | sce_aesram_1k | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b001, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} |
| 8’h0c | sce_pkeram_4k | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b001, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} |
| 8’h0d | sce_aluram_3k | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b001, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} |
| 8’h0e | sce_mimmdpram | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h13 | bioram1kx32 | {3'b100,3'b000, 2'b01, 1'b0, 1'b1, 3'b001, 1'b0, 2'b00} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h14 | fifo128x32<br>(tx_fifo) | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h15 | fifo128x32<br>(rx_fifo) | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h16 | fifo32x19<br>(cmd_fifo) | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h17 | udcmem_1088x64<br>(share_mem) | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h18 | udcmem_1088x64<br>(odb_mem) | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h19 | udcmem_256x64<br>(idb_mem) | {3'b011,3'b100, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} | {3'b001, 3'b010, 2'b00, 1'b0, 1'b0, 3'b000, 1'b0, 2'b00} |
| 8’h1a | acram2kx64 | {3'b100,3'b000, 2'b00, 1'b0, 1'b1, 3'b000, 1'b1, 2'b01} | {3'b011, 3'b000, 2'b01, 1'b0, 1'b1, 3'b000, 1'b0, 2'b00} |

***comments:***

*8’h02 – 8’h05,8’h0f – 8’h12,8’h1b – 8’hff: Reserved*

### SRAM_TRMSR

- Description: SRAM IP Trimming status register
- Address Offset: 0x4004 5004
- Reset Value: 0x0000 0000

|          31           | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| trimming status value |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15:0\]: selected sram trimming data read out.

> The data format is the same as the write data format, TRMCR\[15:0\].

### SRAM_TRMAR

- Description: SRAM IP Trimming set register
- Address Offset: 0x4004 5008
- Reset Value: 0x0000 0000

|    31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| set value |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[31:0\]: write only register. Write 0x0000_005A to load the SRAM trimming value into the target SRAM IP.
- *The AR register always read out all zeros.*

## SRAM Configuration Reference Flow

The Baochip-1x supports different SRAM trimmings at 0.95V and 0.8V working voltage.

All the power-on default values are set at 0.8V working voltage.

*0.95V sign-off frequency : 700MHz (to reach the highest performance)*

*0.8V sign-off frequency : 500MHz*

The CACHE and VEXRAM can be set directly by registers SRAM_CACHE and SRAM_VEXRAM.

The other SRAM IPs can be set through SRAM_TRM\* registers. The detailed flow is as follows :

1)  Set SRAM_TRMCR register with target value:
    - \[23:16\] to **target ID sel value** to set the target SRAM IP.
    - \[15:0\] to **target trimming** **value** to set the target SRAM IP.
2)  Write 0x0000005A to SRAM_TRMAR to load the SRAM_TRMCR to the internal SRAM IP interface configuration.
3)  Read SRAM_TRMSR to double check if your target IP trimming is set correctly.
