# Cryptographic Processor

![Cryptographic processor block diagram](images/cryptographic-processor-block-diagram.png)

- **Channels**
  - XCH: 2 channels, xchrd/xchwr, used for regular data access
  - SCH: 2 channels, schrd/schwr, used for keyslot access or other secure data (code)
  - ICH: 1 channel, chix, used for move the data in the SCERAM internally
- **RAM**
  - SCERAM
    - SCERAM is interfaces for the external access.
    - Segment is the basic data primitive in SCERAM, each segment corresponds to the specific operators or result of the crypto core, and the crypto core will load/store data in the corresponding area before and after the operation.
  - CryptcoreRAM
    - The corerams in each crypto core can NOT be accessed by software (ahbs-mem) and SDMA.
- **workmode**
  - Normal mode (default)
    - Open mode.
    - Any user can use the SCE.
    - All the SCERAM are open.
  - Exclusive mode
    - Only the user with the enabled trust status can enable the exclusive mode.
    - ITCM/SRAM/NorFlash can’t enable the exclusive mode.
    - When entering the exclusive mode, the SCE can only be used by this user before the user quits the mode intentionally.
  - Secure mode

> Based on the exclusive mode, the user with the enabled trust status can enable the secure mode. In secure mode:

- The SCE is only accessible by the owner who enabled the mode.
- To quit the mode, the SCE will be reset and clear all the internal memories.
- The internal memories are written only by the CPU.
- Limited crypto output can be access by outside:
  - Trust authentication pass or not
  - Signature result (e.g. R, s in ECDSA)
  - Public key in KDF
  - Child private key write to keyslot (optional)
  - Etc
- SDMA can access the keyslots belonging to the sceuser. This signal can be used as a global signal, for the ReRAM data access controller.
- When the SCE is set to Exclusive mode or Secure mode, the value of coreuser will be locked into sceuser registers.
- Then the SCE only accepts access/controls from the same user (coreuser = sceuser).
- **Model Address**

| Addresses  | 0x4002 0000　 |      |                |
|:----------:|:-------------:|:----:|:--------------:|
| Model Name |    Offset     | Size |  Description   |
|   SCERAM   |    0x00000    | 32K  |     sceRAM     |
|   GLOBAL   |    0x08000    |  4K  | Global setting |
|    DMA     |    0x09000    |  4K  |  DMA control   |
|  RESERVE   |    0x0A000    |      |       /        |
|    HASH    |    0x0B000    |  4K  |   Hash core    |
|    PKE     |    0x0C000    |  4K  |    Pke core    |
|    AES     |    0x0D000    |  4K  |    Aes core    |
|    RNG     |    0x0E000    |  4K  |   rng module   |
|    ALU     |    0x0F000    |  4K  |                |

## SCERAM

### SCERAM Introduction

- Segment is the basic data primitive in SCERAM, which is composed of predefined address division and some other options.
- SCERAM has been predefined in segments, each segments are bind with the specific input/output data of the crypto hardware core functions.
- In this way each key in the keyslot, logically can only be loaded into the corresponding segment.
- Since each segment is bound with a specific crypto function, for keyslot, each key may only be loaded with a certain segment, so the id of the segment(segid) a key will be loaded into, will also be stored in the acv of the keyslot as the keytype (e.g. hmac-key, p).

### SCERAM Segment Map

| Addresses |  | 0x4002 0000 |  |  |  |  |  |
|---|---|---|---|---|---|---|---|
| Sceram | Segid | Segtype | Name | Segaddr | Seg size(byte) | Description | FIFO |
| Hash | 0 | bi | SEG_LKEY | 0x0000 | 256 | hmac long key | FIFO-0 |
|  | 1 | bi | SEG_KEY | 0x0100 | 256 | hmac key |  |
|  | 2 | bi | SEG_SKEY | 0x0200 | 256 | hmac skey |  |
|  | 3 | bi | SEG_SCRT | 0x0300 | 256 | hmac secret |  |
|  | 4 | bi | SEG_MSG | 0x0400 | 512 | hash msg | FIFO-1 |
|  | 5 | bo | SEG_HOUT | 0x0600 | 256 | hash out |  |
|  | 6 | so | SEG_SOB | 0x0700 | 256 | hash secure out buffer |  |
| Pke | 7 | bi | SEG_PCON | 0x0800 | 0 | pke const |  |
|  | 8 | bi | SEG_PKB | 0x0800 | 1024 | pke pkey buffer |  |
|  | 9 | bI | SEG_PIB | 0x0C00 | 1024 | pke input buffer |  |
|  | 10 | bi | SEG_PSIB | 0x1000 | 1024 | pke secure input buffe |  |
|  | 11 | bo | SEG_POB | 0x1400 | 1024 | pke output buffer |  |
|  | 12 | so | SEG_PSOB | 0x1800 | 1024 | pke secure output buffer |  |
| Aes | 13 | bi | SEG_AKEY | 0x1C00 | 256 | aes key |  |
|  | 14 | bi | SEG_AIB | 0x1D00 | 256 | aes input buffer | FIFO-2 |
|  | 15 | so | SEG_AOB | 0x1E00 | 256 | aes output buffer | FIFO-3 |
| Rng | 16 | bo | SEG_RNGA | 0x1F00 | 1024 | rng buf A | FIFO-4 |
|  | 17 | bo | SEG_RNGB | 0x2300 | 1024 | rng buf B | FIFO-5 |
| Total |  |  |  | 0x2700 | 9.75K |  |  |

Notes:

- Segid: id, ~~but not only id, will be used as keytype, see further explanation~~
- Segtype:
  - Bi: write only, the data can only be used by the crypto cores, and will not be accessed by
  - Bo:read only,
  - So:read only, the so type segment only can output the data(result), and can be accessed by outside(software), or can be moved out by SDMA.
- Segaddr: the base-addr of the segment
- Segsize: the size of segment

### SCERAM Access Control

| **SCERAM** | **NAME** | **SEGTYPE** | **AHBS-MEM** | **XCH** |  | **SCH** |  | **CHIX** |
|---|---|---|---|---|---|---|---|---|
|  |  |  | **AHBSRP/WP** | **XCHRD** | **XCHWR** | **SCHRD** | **SCHWR** | **CHIX** |
| hash | longkey | bi | w |  | w |  | w | w |
|  | key | bi | w |  | w |  | w | w |
|  | skey | bi | w |  | w |  | w | w |
|  | secret | bi | w |  | w |  | w | w |
|  | msg | bi | w |  | w |  | w | w |
|  | hout | bo |  |  |  |  |  | r |
|  | **sob** | **so** | **r** |  |  | **r** |  |  |
| ecc | ecib | bi | w |  | w |  | w | w |
|  | ecsib | bi | w |  | w |  | w | w |
|  | ecob | bo |  |  |  |  |  | r |
|  | **ecsob** | **so** | **r** |  |  | **r** |  |  |
| aes | key | bi | w |  | w |  | w | w |
|  | in | bi | w |  | w |  | w | w |
|  | **out** | **so** | **r** | **r** |  | **r** |  | **r** |
| rng | rng-fifo | bo | r | r | w |  |  | r |

## Global Setting

### Global Setting Introduction

### Global Setting Registers

| Addresses | 0x4002 8000 |  |  |  |  |  |
|---|---|---|---|---|---|---|
| Register Name | Offset | Size | Type | Access | Default | Description |
| GLB_SCEMODE | 0x0000 | 32 | CR | R/W | 0x00000000 | set sce mode |
| GLB_SUBCLKEN | 0x0004 | 32 | CR | R/W | 0x00000000 | sub clk enable |
| GLB_AHBSOPT | 0x0008 | 32 | CR | R/W | 0x00000000 | AHB swap option |
| GLB_BUSYSR | 0x0010 | 32 | SR | R | 0x00000000 | busy status |
| GLB_DONEFR | 0x0014 | 32 | FR | R | 0x00000000 | do flags |
| GLB_ERRFR | 0x0018 | 32 | FR | R | 0x00000000 | error flags |
| GLB_RESETRAM | 0x001C | 32 | AR | W | - | reset RAM |
| GLB _TICKCYC | 0x0020 | 32 | CR | W | 0x00000000 | tick cycle configure |
| GLB _TICKCNT | 0x0024 | 32 | SR | R | 0x00000000 | tick count |
| GLB_FIFOEN | 0x0030 | 32 | CR | R/W | 0x00000000 | fifo enable |
| GLB_FIFOCLR | 0x0034 | 32 | AR | W | 0x00000000 | fifo clr |
| GLB_FIFOCNT0 | 0x0040 | 32 | SR | R | 0x00000000 | fifo0 count |
| GLB_FIFOCNT1 | 0x0044 | 32 | SR | R | 0x00000000 | Fifo1 count |
| GLB_FIFOCNT2 | 0x0048 | 32 | SR | R | 0x00000000 | Fifo2 count |
| GLB_FIFOCNT3 | 0x004C | 32 | SR | R | 0x00000000 | Fifo3 count |
| GLB_FIFOCNT4 | 0x0050 | 32 | SR | R | 0x00000000 | Fifo4 count |
| GLB_FIFOCNT5 | 0x0054 | 32 | SR | R | 0x00000000 | Fifo5 count |
| GLB_FRACERR | 0x0020 | 32 | FR | R | 0x00000000 | access control error flag |
| GLB_TS | 0x00E0<br>~<br>0x00FC | 32 | SR | R | 0x00000000 | trust state vector |

#### GLB_SCEMODE

- Description: SCE mode setup
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     | SCE |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[1-0\]: mode setting:
  - 0: normal mode
  - 1: exclusive mode
  - 2: secure mode

#### GLB_SUBCLKEN

- Description: sub mode clk enable
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |  19  | 18  | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:---:|:---:|:----:|
|     |     |     |     |     |     |     |     |     |     |     | ALU | HASH | PKE | AES | SDMA |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit4: alu
- Bit3: hash
- Bit2: pke
- Bit1: aes
- Bit0: sdma

#### GLB_AHBSOPT

- Description: channel start action register
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |   20   | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     | ENDIAN | XOR | DW  | DWX | DR  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit4: ahb read endian swap
- Bit3: ahb write xor mode
- Bit\[2-0\]: ahb write endian swap, DWX = DW ^ DR
  - Bit2: swap DW
  - Bit1: swap DWX
  - Bit0: swap DR

#### GLB_BUSYSR

- Description: busy status
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23    |    22    |    21    | 20  |  19  | 18  | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:--------:|:--------:|:---:|:----:|:---:|:---:|:----:|
|     |     |     |     |     |     |     |     | SDMA-XCH | SDMA-SCH | SDMA-ICH | ALU | HASH | PKE | AES | TRNG |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[8-0\]: FR
  - Bit8: ram clear busy
  - Bit7: sdma-xch busy
  - Bit6: sdma-sch busy
  - Bit5: sdma-ich busy
  - Bit4: alu busy
  - Bit3: hash busy
  - Bit2: pke busy
  - Bit1: aes busy
  - Bit0: trng busy

#### GLB_DONEFR

Description: done flags

Address Offset: 0x0014

Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23    |    22    |    21    | 20  |  19  | 18  | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:--------:|:--------:|:---:|:----:|:---:|:---:|:----:|
|     |     |     |     |     |     |     |     | SDMA-XCH | SDMA-SCH | SDMA-ICH | ALU | HASH | PKE | AES | TRNG |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: FR
  - Bit7: sdma-xch done
  - Bit6: sdma-sch done
  - Bit5: sdma-ich done
  - Bit4: alu done
  - Bit3: hash done
  - Bit2: pke done
  - Bit1: aes done
  - Bit0: trng done

#### GLB_ERRFR

- Description: error flag
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  |  21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | RAM |     | HASH |     | PKE |     | AES |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[1-0\]: AES ERR
- Bit\[3-2\]: PKE ERR
- Bit\[5-4\]: HASH ERR
- Bit\[7-6\]: RAM ERR

-

#### GLB_RESETRAM

- Description: reset ram (action register)
- Address Offset: 0x001C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| AR  |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: AR
  - 0x5a: reset all alg core & clr ram
  - 0xa5: clr ram

#### GLB_TICKCYC

- Description: clk count/tick cycle (control register)
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | TICK_CYC |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[7 – 0\] clk count / tick cycle, default 0: means 1 clk per tick

#### GLB_TICKCNT

- Description: tick count for the last operation (state register)
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TICK_CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|    15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| TICK_CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit 31 - 0
  - Tick count for the last operation (hash/aes/pke)

#### GLB_FIFOEN

- Description: FIFO enable
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  |   21   | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     | FIFOEN |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[5 – 0\] FIFO enable
  - Bit5: FIFO5 enable
  - Bit4: FIFO4 enable
  - Bit3: FIFO3 enable
  - Bit2: FIFO2 enable
  - Bit1: FIFO1 enable
  - Bit0: FIFO0 enable

#### GLB_FIFOCLR

- Description: FIFO clear action register
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| FIFOCLR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: clear action
  - ff00: clear fifo-0
  - ff01: clear fifo-1
  - ff02: clear fifo-2
  - ff03: clear fifo-3
  - ff04: clear fifo-4
  - ff05: clear fifo-5

#### GLB_FIFOCNT0~5

- Description: fifo0~5 count
- Address Offset: 0x0040~54
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| COUNT |     |     |     |     |     |     |     |     |     |     |     |  F  | AF  |  E  | AE  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-4\]: fifo cnt

> fifo0~fifo5 count

- Bit\[3-0\]: fifo status
  - Bit3: FIFO full
  - Bit2: FIFO almost full
  - Bit1: FIFO empty
  - Bit0: FIFO almost empty

#### GLB_FRACERR

- Description: access control error flag
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | FRACERR |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: error flag

#### GLB_TS

- Description: trust state vector
- Address Offset: 0x00E0~0x00FC
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[31-0\]: Akey\[0~255\] trust bit after certification
- 8 groups \* 32bit= 256 bit
- Trustsate can not be set by software, flags can be set to zero by performing a false run

## SDMA Setting

### SDMA Setting Introduction

SCE is capable of accessing external actively to exchange the data with SCERAM thru SDMA.

- External memory - SCERAM
  - Regular aximaster with 2 channels: xchrd/xchwr, used for regular data access.
  - Secure aximaster with 2 channels: schrd/schwr, used for keyslot access or other secure data (code)
- SCERAM - SCERAM
  - 1 channel: chix, used for move the data in the SCERAM internally
- SDMA can only reach the SCERAM. The coreram in each engine has no data channel to the SDMA.

**Channel**

Channel is a common component designed for SCE responsible for data transfer, by specified source/destination addresses and the specified amount of data under control:

The transfer of the channel is based on the segment, and the data for each transfer task will be completed within the specified segment. If the address exceeds the range of the segment, the wrap will return to the start of the segment.

![SDMA channel transfer diagram](images/sdma-channel-transfer-diagram.png)

- read/write port
  - The address is actually made up by (xpseg + xpptr). The xpseg is the baseaddr of each segment.
  - During a bulk transfer the address will not exceed the given segment.
- transcfg: transfer configuration
  - The segment baseaddr for read/write port
  - The segment size for read/write port
  - The start pointer for read/write port
  - The data size for the transfer
- chnlopt: channel potions
  - Endian conversion
  - XOR/AND/OR the destination and the source by bit and write to destination
  - All 0, all 1 warning
  - Compare with a given number (e.g. prime number)
  - Compare with the destination data

### SDMA Setting Registers

| Addresses | 0x4002 9000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| CHSTART_AR | 0x0000 | 32 | AR | W | \- | start action register |
| XCHCR_FUNC | 0x0010 | 32 | CR | R/W | 0x00000000 | xch function |
| XCHCR_OPT | 0x0014 | 32 | CR | R/W | 0x00000000 | xch option |
| XCHCR_AXSTART | 0x0018 | 32 | CR | R/W | 0x00000000 | xch axi start address |
| XCHCR_SEGID | 0x001C | 32 | CR | R/W | 0x00000000 | xch segment id |
| XCHCR_SEGSTART | 0x0020 | 32 | CR | R/W | 0x00000000 | xch segment start point |
| XCHCR_TRANSIZE | 0x0024 | 32 | CR | R/W | 0x00000000 | xch transfer size |
| SCHCR_FUNC | 0x0030 | 32 | CR | R/W | 0x00000000 | sch function |
| SCHCR_OPT | 0x0034 | 32 | CR | R/W | 0x00000000 | sch option |
| SCHCR_AXSTART | 0x0038 | 32 | CR | R/W | 0x00000000 | sch axi start address |
| SCHCR_SEGID | 0x003C | 32 | CR | R/W | 0x00000000 | sch segment id |
| SCHCR_SEGSTART | 0x0040 | 32 | CR | R/W | 0x00000000 | sch segment start point |
| SCHCR_TRANSIZE | 0x0044 | 32 | CR | R/W | 0x00000000 | sch transfer size |
| ICHCR_OPT | 0x0050 | 32 | CR | R/W | 0x00000000 | ich option |
| ICHCR_SEGID | 0x0054 | 32 | CR | R/W | 0x00000000 | ich read/write segment id |
| ICHCR_RPSTART | 0x0058 | 32 | CR | R/W | 0x00000000 | ich read segment start pointer |
| ICHCR_WPSTART | 0x005C | 32 | CR | R/W | 0x00000000 | ich write segment start pointer |
| ICHCR_TRANSIZE | 0x0060 | 32 | CR | R/W | 0x00000000 | ich transfer size |

#### CHSTART_AR

- Description: channel start action register
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|      31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| start action |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: start action
  - 5a: ich start
  - a5: xch start
  - aa: sch start

#### XCHCR_FUNC

Description: XCH channel read/write function

Address Offset: 0x0010

Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | R/W |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- 0x0: xch axi read
- 0x1: xch axi write

#### XCHCR_OPT

- Description: XCH channel option
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
|  |  |  |  |  |  |  |  | AWLEN/ARLEN |  |  | WRITE ENDIAN SWAP | XOR MODE | READ ENDIAN SWAP |  |  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[9:8\] axi_prot
  - axi_prot\[9\]: 0: secure access 1: non-secure
  - axi_prrot\[8\]: 1: privilege
- Bit\[7-5\]: axi awlen/arlen
- Bit4: axi write endian swap
- Bit3: axi read xor mode
- Bit\[2-0\]: axi read endian swap

#### XCHCR_AXSTART

- Description: XCH channel axi start address
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

|        31         | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| AXI START ADDRESS |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|        15         | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| AXI START ADDRESS |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: axi start address

#### XCHCR_SEGID

- Description: XCH channel read or write segment ID
- Address Offset: 0x001C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23   | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | SEG-ID |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: segment ID

#### XCHCR_SEGSTART

- Description: XCH channel segment start pointer
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  |       29       | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### XCHCR_TRANSIZE

- Description: XCH channel transfer size
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

|  31  | 30  |  29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----:|:---:|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|      |     | SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |
|  15  | 14  |  13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| SIZE |     |      |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[29-0\]: size

#### SCHCR_FUNC

- Description: SCH channel read/write function
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | R/W |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- 0x0: sch axi read
- 0x1: sch axi write

#### SCHCR_OPT

- Description: SCH channel option
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
|  |  |  |  |  |  |  |  | AWLEN/ARLEN |  |  | WRITE ENDIAN SWAP | XOR MODE | READ ENDIAN SWAP |  |  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[9:8\] axi_prot
  - axi_prot\[9\]: 0: secure access 1: non-secure
  - axi_prrot\[8\]: 1: privilege
- Bit\[7-5\]: axi awlen/arlen
- Bit4: axi write endian swap
- Bit3: axi read xor mode
- \[Bit\[2-0\]: axi read endian swap

#### SCHCR_AXSTART

- Description: SCH channel axi start address
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

|        31         | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| AXI START ADDRESS |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|        15         | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| AXI START ADDRESS |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- \[Bit\[31-0\]: axi start address

#### SCHCR_SEGID

- Description: SCH channel read or write segment ID
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23   | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | SEG-ID |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- \[Bit\[7-0\]: segment ID

#### SCHCR_SEGSTART

- Description: SCH channel segment start pointer
- Address Offset: 0x0040
- Reset Value: 0x0000 0000

| 31  | 30  |       29       | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- \[Bit\[13-0\]: pointer

#### SCHCR_TRANSIZE

- Description: SCH channel transfer size
- Address Offset: 0x0044
- Reset Value: 0x0000 0000

|  31  | 30  |  29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----:|:---:|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|      |     | SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |
|  15  | 14  |  13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| SIZE |     |      |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[29-0\]: size

#### ICHCR_OPT

- Description: ICH channel option
- Address Offset: 0x0050
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |     19      | 18  | 17  |    16    |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----------:|:---:|:---:|:--------:|
|     |     |     |     |     |     |     |     |     |     |     |     | ENDIAN SWAP |     |     | XOR MODE |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[3-1\]: ich endian swap
- Bit0: ich xor mode

#### ICHCR_SEGID

- Description: ICH channel read and write segment ID
- Address Offset: 0x0054
- Reset Value: 0x0000 0000

|     31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  |      23      | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| READ SEG ID |     |     |     |     |     |     |     | WRITE SEG ID |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-8\]: ich read seg id
- Bit\[7-0\]: ich write seg id

#### ICHCR_RPSTART

- Description: ICH channel read segment start pointer
- Address Offset: 0x0058
- Reset Value: 0x0000 0000

| 31  | 30  |       29       | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### ICHCR_WPSTART

- Description: ICH channel write segment start pointer
- Address Offset: 0x005C
- Reset Value: 0x0000 0000

| 31  | 30  |       29       | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### ICHCR_TRANSIZE

- Description: ICH channel transfer size
- Address Offset: 0x0060
- Reset Value: 0x0000 0000

| 31  | 30  |  29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: size

## Hash Processor (HASH)

### HASH Introduction

- **Segment Define**
  - Hashram.longkey
    - When the K of HMAC is longer than the block size, the K needs to be prehash additionally to get a blocksized K’ = H(K).
    - This seg is for the K.
    - This seg can be set as fifo by software.
  - Hashram.key: For the otherwise of above.
  - Hashram.skey: where the hashcore will get the key from for no-output(sob) HMAC.
  - Hashram.secret: Input the prestored HMAC secret to be compared.
  - Hashram.msg: The msg to be hashed.
    - This seg can be set as fifo by software, when the msg is big block data, software can set the SDMA load the whole msg data block to this fifo, and set combohash in multi-hash mode. Then the whole msg block will be loaded and hashed continuously without software intervention.
  - Hashram.hout: The digest result of the hash, or the HMAC result.
  - Hashram.sob: secure output buf, this output buf can be accessed by outside, or moved out by SDMA.
- **Process Flow**
  - the HMAC is started
  - Crypto core will load the key from the SCERAM Hashram **key/skey** segment
  - Load the msg from the **msg** segment,
  - Write back the result into the **hout/sob** segment

> The hashctrl can’t load other data outside the segment. The software can only set the offset address inside the segment.

- **Algorithm Define**

| **Algorithm** | **Procedure** | **Remarks** |
|---|---|---|
| hash-INIT | fill all parameter from SEG_LKEY<br>set HASH_CRFUNC = HF_INIT<br>set HASH_AR<br>wait & clear HASH_FR[0] | do it once after power on |
| SHA256/512<br>BLAKE2s/2b/3 | case1: start from the first hash<br>set HASH_OPT2.ifstart = 1<br>set HASH_OPT1 (hashcnt)<br>set SEG_MSG, by SW/DMA/FIFO, can be mixed<br>set HASH_CRFUNC<br>wait & clear HASH_FR[0]<br>get SEG_HOUT/SOB<br>case2: start from the middle state<br>set HASH_OPT2.ifstart = 0<br>set HASH_OPT1 (hashcnt)<br>set SEG_HOUT<br>set SEG_MSG, by SW/DMA/FIFO<br>set HASH_CRFUNC<br>wait & clear HASH_FR[0]<br>get SEG_HOUT/SOB |  |
| HMAC | Longkey(keylen > msglen)<br>set SEG_LKEY, by SW/DMA/FIFO<br>set HASH_CRFUNC = keyhash<br>wait & clear HASH_FR[0]<br>SEG_KEY is ready<br>pass1<br>set SEG_KEY/SKEY or from longkey<br>set SEG_MSG, by SW/DMA/FIFO, can be mixed<br>set HASH_OPT2.ifstart<br>set HASH_OPT1 (hashcnt)<br>set HASH_CRFUNC = hmacpass1<br>wait & clear HASH_FR[0]<br>pass2-case1:<br>set HASH_CRFUNC = hmacpass2<br>wait & clear HASH_FR[0]<br>get HOUT/SOB<br>pass2-case2:<br>set SEG_SCRT<br>set HASH_OPT2.scrtchk<br>set HASH_CRFUNC = hmacpass2<br>wait & clear HASH_FR[0]<br>get status |  |

### HASH Registers

| Addresses | 0x4002 B000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| HASH_CRFUNC | 0x0000 | 32 | CR | R/W | 0x00000000 | hash control function |
| HASH_AR | 0x0004 | 32 | AR | W | \- | hash start action register |
| HASH \_SRMFSM | 0x0008 | 32 | SR | R | 0x00000000 | mfsm status register |
| HASH \_FR | 0x000C | 32 | FR | R | 0x00000000 | hash flag register |
| HASH_OPT1 | 0x0010 | 32 | CR | R/W | 0x00000000 | hash count |
| HASH_OPT2 | 0x0014 | 32 | CR | R/W | 0x00000000 | hash options2 |
| HASH_OPT3 | 0x0018 | 32 | CR | R/W | 0x00000000 | hash options3 |
| HASH_OPT4 | 0x001C | 32 | CR | R/W | 0x00000000 | hash options2 |
| HASH \_SEGPTR_LKEY | 0x0020 | 32 | CR | R/W | 0x00000000 | pointer of seg_LKEY |
| HASH \_SEGPTR_KEY | 0x0024 | 32 | CR | R/W | 0x00000000 | pointer of seg_KEY |
| HASH \_SEGPTR_SKEY | 0x0028 | 32 | CR | R/W | 0x00000000 | pointer of seg_SKEY |
| HASH \_SEGPTR_SCRT | 0x002C | 32 | CR | R/W | 0x00000000 | pointer of seg_SCRT |
| HASH \_SEGPTR_MSG | 0x0030 | 32 | CR | R/W | 0x00000000 | pointer of seg_MSG |
| HASH \_SEGPTR_HOUT | 0x0034 | 32 | CR | R/W | 0x00000000 | pointer of seg_HOUT |
| HASH \_SEGPTR_SOB | 0x0038 | 32 | CR | R/W | 0x00000000 | pointer of seg_SOB |
| HASH \_SEGPTR_HASH_RESULT | 0x003C | 32 | CR | R/W | 0x00000000 | pointer of all hash output |

#### HASH_CRFUNC

- Description: hash control function description
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | function |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit 7 - 0
  - 0x00 HF_SHA256
  - 0x01 HF_SHA512
  - 0x02 HF_RIPMD
  - 0x03 HF_BLK2s
  - 0x04 HF_BLK2b
  - 0x05 HF_BLK3
  - 0x06 HF_SHA3
  - 0x40 HF_HMAC256_KEYHASH
  - 0x50 HF_HMAC256_PASS1
  - 0x60 HF_HMAC256_PASS2
  - 0x41 HF_HMAC512_KEYHASH
  - 0x51 HF_HMAC512_PASS1
  - 0x61 HF_HMAC512_PASS2
  - 0xFF HF_INIT

#### HASH_AR

- Description: hash start AR (action register)
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|        31         | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 0x5A (start hash) |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: 0x5A start hash

#### HASH_SRMFSM

- Description: hash mfsm SR (status register), for debug or check status.
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

No more information ?

#### HASH_FR

- Description: hash FR (flag register).
- Address Offset: 0x000C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  |    16     |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---------:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     | TASK DONE |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: check pass
- Bit3: check done
- Bit3: chnli done
- Bit2: chnlo done
- Bit1: hash done
- Bit0: mfsm done

#### HASH_OPT1

- Description: hash count, the actual hash count is hashcnt+1
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| HASH CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: hashcnt, the actual hash count is hashcnt+1

#### HASH_OPT2

- Description: hash control option2
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  |   18    |  17   |   16    |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:-----:|:-------:|
|     |     |     |     |     |     |     |     |     |     |     |     |     | IFSTART | IFSOB | SCRTCHK |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: sob preproc(for schnorr)
- Bit4: hout preproc(for schnorr)
- Bit2: ifstart start from the 1st block
- Bit1: ifsob hash result write to seg-sob
- Bit0: scrtchk check the secret (no digest output)

#### HASH_OPT3

- Description: indicate if the seg is little endian
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |     23      | 22  |  21  | 20  |  19  |  18  | 17  |    16     |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----------:|:---:|:----:|:---:|:----:|:----:|:---:|:---------:|
|     |     |     |     |     |     |     |     | HASH RESULT | SOB | HOUT | MSG | SCRT | SKEY | KEY | LKEY/INIT |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- For each bit in 0~7, indicate if the seg is little endian
  - Bit0: SEG_LKEY / INIT
  - Bit1: SEG_KEY
  - Bit2: SEG_SKEY
  - Bit3: SEG_SCRT
  - Bit4: SEG_MSG
  - Bit5: SEG_HOUT
  - Bit6: SEG_SOB
  - Bit7: Hash result

#### HASH_OPT4

- Description: hash blake t0 inc
- Address Offset: 0x001C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |  23   | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | VALUE |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: value
  - 0x40 for blk 2s
  - 0x80 for blk 2b
  - any value is acceptable

#### HASH_SEGPTR_LKEY

- Description: Pointer to segment of LKEY (long key)
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_LKEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_KEY

- Description: Pointer to segment of KEY
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_KEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_SKEY

- Description: Pointer to segment of SKEY (secret key)
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_SKEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_SCRT

- Description: Pointer to segment of SCRT (Input the prestored HMAC secret to be compared)
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_SCRT |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_MSG

- Description: Pointer to segment of MSG (message)
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_MSG |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_HOUT

- Description: Pointer to segment of HOUT (digest result of the hash)
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_HOUT |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_SOB

- Description: Pointer to segment of SOB (secure output buf)
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_SOB |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### HASH_SEGPTR_HASH_RESULT

- Description: pointer of for all hash output
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

| 31  | 30  |             29             | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:--------------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | POINTER TO SEG_HASH_RESULT |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

## Public Key Encrypt (PKE)

### PKE Introduction

- **Segment Define**
  - Eccram.ecib: ecc input buffer, for regular data/point/const for ECC
  - Eccram.ecsib: ecc input buffer for private key (the integer of point-mult)
  - Eccram.ecob: ecc output buffer, this buffer is only for SCE internal access.
  - Eccram.ecsob: ecc secure output buffer, this output buffer can be accessed by outside, or moved out by SDMA.
- **Algorithm Define**

| **Algorithm** | **Procedure** | **Remarks** |
|---|---|---|
| PIR_RSAINI | set pke_optnw/optew<br>set N/H to SEG_PCON(+sfr_segptr_PCON)<br>(for RSAMA/RSAMS, set optmask = 0x1)<br>set pke.crfunc = PIR_RSAINIT<br>wait & clear pke.sfr_fr[0] | RSA initialization |
| PIR_ECINIT | set pke_optnw<br>set P/A/H to SEG_PCON(+sfr_segptr_PCON)<br>set pke.crfunc = PIR_ECINIT<br>wait & clear pke.sfr_fr[0] | ECC initialization |
| PIR_INVINIT | set pke_optnw<br>set P to SEG_PCON(+sfr_segptr_PCON)<br>set pke.crfunc = PIR_INVINIT<br>wait & clear pke.sfr_fr[0] | Invert initialization |
| PIR_RSAME | set R1 to SEG_PIB(+sfr_segptr_PIB0)<br>set E to SEG_PKB(+sfr_segptr_PKB)<br>set pke.crfunc = PIR_RSAME<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | RSA module exponentiation |
| PIR_RSAMM | set X to SEG_PIB(+sfr_segptr_PIB0)<br>set Y to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | RSA module multiply |
| PIR_RSAMA | set X to SEG_PIB(+sfr_segptr_PIB0)<br>set Y to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | rsa modular add |
| PIR_RSAMS | set X to SEG_PIB(+sfr_segptr_PIB0)<br>set Y to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | rsa modular sub |
| PIR_ECMM | set X to SEG_PIB(+sfr_segptr_PIB0)<br>set Y to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC module multiply |
| PIR_ECMA | set X to SEG_PIB(+sfr_segptr_PIB0)<br>set Y to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC module add |
| PIR_ECMS | set X to SEG_PIB(+sfr_segptr_PIB0)<br>set Y to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC module subtract |
| PIR_MODIN | set U to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_MODINV<br>wait & clear pke.sfr_fr[0]<br>check sfr_sr.modinvready<br>if yes, get result from SEG_POB(+sfr_segptr_POB) | module Invert |
| PIR_ECI2MA | set Q0I to SEG_PIB(+sfr_segptr_PIB0)<br>set Q1I to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>(optional)get Q0M/Q1M from SEG_POB(+sfr_segptr_POB)<br>ready E*PA | ECC domain integer to Montgomery add |
| PIR_EDI2MA | set Q0I to SEG_PIB(+sfr_segptr_PIB0)<br>set Q1I to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>(optional)get Q0M/Q1M from SEG_POB(+sfr_segptr_POB)<br>ready E*PA | ECDSA |
| PIR_ECI2MD | set Q0I to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>(optional)get Q0M from SEG_POB(+sfr_segptr_POB)<br>ready E*PD | ECC domain integer to Montgomery double |
| PIR_EDI2MD: | set Q0I to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>(optional)get Q0M from SEG_POB(+sfr_segptr_POB)<br>ready E*PD | ECDSA |
| PIR_ECM2I | set Q0M to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get Q0I from SEG_POB(+sfr_segptr_POB) | ECC domain Montgomery to integer |
| PIR_EDM2I | set Q0M to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get Q0I from SEG_POB(+sfr_segptr_POB) | ECDSA |
| PIR_ECPA | set Q0M to SEG_PIB(+sfr_segptr_PIB0)<br>set Q1M to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC point add |
| PIR_EDPA | set Q0M to SEG_PIB(+sfr_segptr_PIB0)<br>set Q1M to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECDSA |
| PIR_ECPD | set Q0M to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC Point double |
| PIR_EDPD | set Q0M to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECDSA |
| PIR_ECPM | set P0M to SEG_PIB(+sfr_segptr_PIB0)<br>set P1M to SEG_PIB(+sfr_segptr_PIB1)<br>set K to SEG_PKB(+sfr_segptr_PKB)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC Point multiply |
| PIR_EDPM | set P0M to SEG_PIB(+sfr_segptr_PIB0)<br>set P1M to SEG_PIB(+sfr_segptr_PIB1)<br>set K to SEG_PKB(+sfr_segptr_PKB)<br>set pke.crfunc = PIR_*<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECDSA |
| PIR_ECINV | set U to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_ECINV<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | ECC Invert |
| PIR_X25519 | set Q0 to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_X25519<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | X25519（Curve25519）algorithm |
| PIR_GCD | set A to SEG_PIB(+sfr_segptr_PIB0)<br>set B to SEG_PIB(+sfr_segptr_PIB1)<br>set pke.crfunc = PIR_GCD<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) | gcd algorithm |
| r mod L | ec/ed init (P = L)<br>set sfr_optrw (for 128b, set 'h80/'d128)<br>set sfr_optew(384/256/128)/sfr_optnw(256)<br>set r3/r2/r1/r0 to SEG_PIB(+sfr_segptr_PIB0)<br>set pke.crfunc = PIR_RML<br>wait & clear pke.sfr_fr[0]<br>get result from SEG_POB(+sfr_segptr_POB) |  |
| 4096bit mod N (4000bit | (A+B) %N A < 2^4096, B < 2^4096, N < 2^4000<br>A = x * 2^2048 + y<br>set X = x, Y = 2^2048<br>run PKE MM : X*Y %N<br>get the result R0<br>set X = R0, Y = y<br>run PKE MA : X+Y%N<br>get the result R1<br>set X = R0, Y = R1<br>run PKE MA : X+Y%N<br>get the result RA<br>then get RB in same way<br>set X = RA, Y = RB<br>run PKE MA : X+Y%N<br>get R as (A+B)%N |  |

### PKE Registers

| Addresses | 0x4002 C000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| PKE_CRFUNC | 0x0000 | 32 | CR | R/W | 0x00000000 | pke control function |
| PKE_AR | 0x0004 | 32 | AR | W | \- | pke start action register |
| PKE_SR | 0x0008 | 32 | SR | R | 0x00000000 | pke status register |
| PKE_FR | 0x000C | 32 | FR | R | 0x00000000 | pke flag register |
| PKE_OPTNW\` | 0x0010 | 32 | CR | R/W | 0x00000000 | pke module length |
| PKE \_OPTEW | 0x0014 | 32 | CR | R/W | 0x00000000 | pke exponent length |
| PKE \_OPTRW | 0x0018 | 32 | CR | R/W | 0x00000000 | optrw |
| PKE \_OPTLTX | 0x001C | 32 | CR | R/W | 0x00000000 | little endian mode |
| PKE \_OPTMASK | 0x0020 | 32 | CR | R/W | 0x00000000 | pke options mask |
| PKE \_MIMMCR | 0x0024 | 32 | CR | R/W | 0x00000000 | Pke MM control |
| PKE \_SEGPTR_PCON | 0x0030 | 32 | CR | R/W | 0x00000000 | pointer PCON |
| PKE \_SEGPTR_PIB0 | 0x0034 | 32 | CR | R/W | 0x00000000 | pointer0 of seg-PIB/PSIB |
| PKE \_SEGPTR_PIB1 | 0x0038 | 32 | CR | R/W | 0x00000000 | pointer1 of seg-PIB/PSIB |
| PKE \_SEGPTR_PKB | 0x003C | 32 | CR | R/W | 0x00000000 | pointer of seg-PKB |
| PKE \_SEGPTR_POB | 0x0040 | 32 | CR | R/W | 0x00000000 | pointer of seg-POB/PSOB |

#### PKE_CRFUNC

- Description: pke control function description
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| PCORE IR |     |     |     |     |     |     |     | FUNCTION |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-8\]: Pcore ir
  - (dev only) when func = PIR_PCORE, the ir of pcore is pcore_ir
- Bit\[7-0\]: Function
  - 0x01 localparam PIR_ECINIT
  - 0x02 localparam PIR_ECMM
  - 0x03 localparam PIR_ECI2MA
  - 0x04 localparam PIR_ECI2MD
  - 0x05 localparam PIR_ECPA
  - 0x06 localparam PIR_ECPD
  - 0x07 localparam PIR_ECM2I
  - 0x08 localparam PIR_ECINV
  - 0x09 localparam PIR_ECMA
  - 0x0a localparam PIR_ECMS
  - 0x0b localparam PIR_ECPM
  - 0x11 localparam PIR_RSAINIT
  - 0x12 localparam PIR_RSAMM
  - 0x13 localparam PIR_RSAME
  - 0x18 localparam PIR_MODINV
  - 0x19 localparam PIR_RSAMA
  - 0x1A localparam PIR_RSAMS
  - 0x23 localparam PIR_EDI2MA
  - 0x24 localparam PIR_EDI2MD
  - 0x25 localparam PIR_EDPA
  - 0x26 localparam PIR_EDPD
  - 0x27 localparam PIR_EDM2I
  - 0x2b localparam PIR_EDPM
  - 0x3b localparam PIR_X25519
  - 0x51 localparam PIR_GCD
  - 0x81 localparam PIR_RMODL
  - 0xfe localparam PIR_INVINIT
  - 0xff localparam PIR_PCORE

#### PKE_AR

- Description: pke start AR (action register)
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|        31        | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 0x5A (start pke) |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: 0x5A start pke

#### PKE_SR

- Description: pke SR (status register), for debug or check status.
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23    | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | mfsm sr |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit8: modinvready, mod inv valid
- Bit\[7-0\]: mfsm sr, for debug or check status

#### PKE_FR

- Description: pke FR (flag register).
- Address Offset: 0x000C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |  20   |  19   |  18   | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|:-----:|:-----:|:---:|:----:|
|     |     |     |     |     |     |     |     |     |     |     | chnlx | chnli | chnlo | pke | mfsm |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit4: chnlx done
- Bit3: chnli done (channel input done)
- Bit2: chnlo done (channel output done)
- Bit1: pke done
- Bit0: mfsm done (mfsm?)

#### PKE_OPTNW

- Description: pke modulo(N) length (valid: 64~4096)
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31  | 30  | 29  |     28     | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:----------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     | length of N |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[12-0\]: length of N, valid: 64~4096

#### PKE_OPTEW

- Description: pke exponentiation (E) length (valid: 64~4096)
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31  | 30  | 29  |     28      | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:-----------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     | length of E |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[12-0\]: length of E, valid: 64~4096

#### PKE_OPTRW

- Description: pke parameter (R) length for "R mod L"
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  |  25   | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     | OPTRW |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[9-0\]: R length for "R mod L", must base on 32bit (64, 128 ...), \[4:0\] will be ignored

#### PKE_OPTLTX

Description: pke little endian mode

Address Offset: 0x001C

Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  |    20    | 19  |     18     |     17     |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:----------:|:----------:|:----:|
|     |     |     |     |     |     |     |     |     |     |     | POB/PSOB | PKB | PIB1/PSIB1 | PIN0/PSIB0 | PCON |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit4: POB/PSOB
- Bit3: PKB
- Bit2: PIB1/PSIB1
- Bit1: PIB0/PSIB0
- Bit0: PCON

#### PKE_OPTMASK

- Description: pke options mask
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

|  31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| mask |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: mask
  - Bit0: initial hcal mask (set 1 to skip hcal), see RSAINIT
  - Bit1: set 0, initial H buf for P, this is for MA/MS, it's only valid when optmask\[0\] is set

#### PKE_MIMMCR

Description: pke

Address Offset: 0x0024

Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  |   18   | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|
|     |     |     |     |     |     |     | sel |     |     |     |     | sec | Opt-pl |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit8: mmsel, =0,fips single mac; =1, mimm 4 mac
- Bit3: opt_sec, =1 enable mac security
- Bit\[2-0\]: opt_pl
  - =3, 4 mac
  - =2, 3 mac
  - =1, 2 mac
  - =0, 1 mac

#### PKE_SEGPTR_PCON

- Description: Pointer to segment of PCON
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_PCON |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### PKE_SEGPTR_PIB0

- Description: Pointer0 to segment of PIB/PSIB (input buffer)
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_PIB0 |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### PKE_SEGPTR_PIB1

- Description: Pointer1 to segment of PIB/PSIB
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

| 31  | 30  |         29          | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:-------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_PIB1 |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### PKE_SEGPTR_PKB

- Description: Pointer to segment of PKB
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_PKB |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### PKE_SEGPTR_POB

- Description: Pointer to segment of POB/PSOB
- Address Offset: 0x0040
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_POB |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

## Advanced Encryption Standard (AES)

### AES Introduction

- **Segment Define**
  - Aesram.key: aes key
  - Aesram.in: aes input data buffer, this buffer can be set as a FIFO.
  - Aesram.out: aes output data buffer, can be set as a FIFO
- **Algorithm Define**

| **Algorithm** | **Procedure** | **Remarks** |
|---|---|---|
| AF_KS | set key to SEG_AKEY(+AES_SEGPTR_AKEY)<br>set AES_CRFUNC = AF_KS<br>wait & clear AES _FR[0] |  |
| AF_ENC | set AES _OPT2 (aescnt)<br>set AES _OPT1 (mode,keylen)<br>set DIN to SEG_AIB, by SW/FIFO/SDMA<br>set AES_CRFUNC = AF_ENC/DEC<br>wait & clear AES_FR[0]<br>get DOUT from SEG_AOB, by SW/FIFO/SDMA |  |
| AF_DEC | set AES _OPT2 (aescnt)<br>set AES _OPT1 (mode,keylen)<br>set DIN to SEG_AIB, by SW/FIFO/SDMA<br>set AES_CRFUNC = AF_ENC/DEC<br>wait & clear AES_FR[0]<br>get DOUT from SEG_AOB, by SW/FIFO/SDMA |  |

### AES Registers

| Addresses | 0x4002 D000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| AES_CRFUNC | 0x0000 | 32 | CR | R/W | 0x00000000 | aes func |
| AES \_AR | 0x0004 | 32 | AR | W | \- | aes start action register |
| AES \_SRMFSM | 0x0008 | 32 | SR | R | 0x00000000 | mfsm status register |
| AES \_FR | 0x000C | 32 | FR | R | 0x00000000 | flag register |
| AES \_OPT1 | 0x0010 | 32 | CR | R/W | 0x00000000 | aes option |
| AES \_OPT2 | 0x0014 | 32 | CR | R/W | 0x00000000 | aes cnt |
| AES \_OPTLTX | 0x0018 | 32 | CR | R/W | 0x00000000 | aex endian trans |
| AES \_MASKSEED | 0x0020 | 32 | CR | R/W | 0x00000000 | Mask seed |
| AES \_MASKSEEDAR | 0x0024 | 32 | AR | W | \- | Mask seed update |
| AES \_SEGPTR_IV | 0x0030 | 32 | CR | R/W | 0x00000000 | pointer of IV |
| AES \_SEGPTR_AKEY | 0x0034 | 32 | CR | R/W | 0x00000000 | pointer of seg-AKEY |
| AES \_SEGPTR_AIB | 0x0038 | 32 | CR | R/W | 0x00000000 | pointer of seg-AIB |
| AES \_SEGPTR_AOB | 0x003C | 32 | CR | R/W | 0x00000000 | pointer of seg-AOB |

#### AES_CRFUNC

- Description: aes control function description
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  |   18   | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     | CRFUNC |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:
  - 0: AF_KS
  - 1: AF_ENC
  - 2: AF_DEC

#### AES_AR

- Description: AES start AR (action register)
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|        31         | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 0x5A (start hash) |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]:0x5A start AES

#### AES_SRMFSM

- Description: AES mfsm SR (status register), for debug or check status.
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

No more information?

#### AES_FR

- Description: hash FR (flag register).
- Address Offset: 0x000C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  |  19   |  18   | 17  |  16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|:-----:|:---:|:----:|
|     |     |     |     |     |     |     |     |     |     |     |     | chnli | chnlo | aes | mfsm |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit3: chnli done
- Bit2: chnlo done
- Bit1: aes done
- Bit0: mfsm done

#### AES_OPT1

- Description: AES option
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  |  22  | 21  | 20  | 19  | 18  |  17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:---:|:---:|:---:|:---:|:----:|:---:|
|     |     |     |     |     |     |     |     |     | MODE |     |     |     |     | KLEN |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[6:4\]: OPT_MODE
  - 0: MODE_ECB
  - 1: MODE_CBC
  - 2: MODE_CTR
  - 3: MODE_CFB
  - 4: MODE_OFB
- Bit\[1:0\]: OPT_KLEN
  - 00: 128
  - 01: 192
  - 10: 256

#### AES_OPT2

- Description: ASES count
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]: AES cnt

#### AES_OPTLTX

- Description: AES endian trans
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     | AOB | AIB | KEY | IV  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: ctr mode, counter is word\[3\](=1) or word\[0\](=0)
- Bit4: ctr mode, counter is little/big endian
- Bit3: AOB seg load
- Bit2: AIB seg load
- Bit1: KEY seg load
- Bit0: IV seg load

#### AES_MASKSEED

- Description: ASES Mask seed
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

|  31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Seed |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|  15  | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| Seed |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: Mask seed

#### AES_MASKSEEDAR

- Description: ASES Mask seed enable
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| \-  |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
| 15  | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| \-  |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: write 5a to update mask seed

#### AES_SEGPTR_IV

- Description: AES Pointer to segment of IV, IV is in seg-AKEY
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_KEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### AES_SEGPTR_AKEY

- Description: AES Pointer to segment of AKEY
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_KEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### AES_SEGPTR_AIB

- Description: AES Pointer to segment of AIB
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_KEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

#### AES_SEGPTR_AOB

- Description: AES Pointer to segment of AOB
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

| 31  | 30  |         29         | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:------------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | pointer to seg_KEY |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[13-0\]: pointer

## Random Number Generator (RNG)

### RNG Introduction

- **Segment Define**
  - rng data buffer
  - This buf can be set as a FIFO, trng core fill the data.
  - Can be set as a streaming FIFO, when the FIFO is full, writing new data will drop the oldest data.
  - Can be set in XOR mode, for user salting the TRNG buffer with external entropy source.

### RNG Production Process

![RNG production process diagram](images/rng-production-process.png)

- Digitalization
- Healthtest
- Buf
- postprocess

### RNG Main Features

- compatible with AIS31 PTG.2, NIST 800-90A/B/C
- noise source
  - 2~8 configurable
  - parity filter configurable
  - dedicate ctrl module
- conditioning
  - support raw data read & write, done by software
- Postprocess
  - algorithm: DRBG_AES128 or LFSR configurable
  - auto mode: postprocessing pakage configured by software
  - manual mode: software implement use AES engine
- Test
  - total failure: consecutive 21~41 0 or 1
  - test/health test
  - online test: support software implementation
  - post test: support software implementation
- raw data buf
  - density: 256bit (for DRBG_AES128)
  - read: readable by software for online test and conditioning
  - write: writable by software for personalzation_string,additional_input

### RNG Registers

|   Addresses   | 0x4002 E000 |      |       |        |            |             |
|:-------------:|:-----------:|:----:|:-----:|:------:|:----------:|:-----------:|
| Register Name |   Offset    | Size | Type  | Access |  Default   | Description |
|   RNG_CRSRC   |   0x0000    |  32  |  CR   |  R/W   | 0x00000000 |             |
|   RNG_CRANA   |   0x0004    |  32  |  CR   |  R/W   | 0x00000000 |             |
| RNG_POSTRPOC  |   0x0008    |  32  |  CR   |  R/W   | 0x00000000 |             |
|    RNG_OPT    |   0x000C    |  32  |  CR   |  R/W   | 0x00000000 |             |
|    RNG_SR     |   0x0010    |  32  |  SR   |  R/W   | 0x00000000 |             |
|    RNG_AR     |   0x0014    |  32  |  AR   |  R/W   | 0x00000000 |             |
|   RNG_DRPSZ   |   0x0020    |  32  | SFTIN |  R/W   | 0x00000000 |             |
|   RNG_DRGEN   |   0x0024    |  32  | SFTIN |  R/W   | 0x00000000 |             |
| RNG_DRRESEED  |   0x0028    |  32  | SFTIN |  R/W   | 0x00000000 |             |
|    RNG_BUF    |   0x0030    |  32  | SFTIN |  R/W   | 0x00000000 |             |
|   RNG_CHAIN   |   0x0040    |  32  |  CR   |  R/W   | 0x00000000 |             |
|   RNG_CHAIN   |   0x0044    |  32  |  CR   |  R/W   | 0x00000000 |             |

#### RNG_CRSRC

- Description: rng control function description
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  |    27     | 26  | 25  | 24  | 23  | 22  | 21  |    20     | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---------:|:---:|:---:|:---:|:---:|
|     |     |     |     | rnghf_cfg |     |     |     |     |     |     | rnglf_sel |     |     | hf  | lf  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: rnglf_en, low frequency enable
- Bit\[1\]: rnghf_en, high frequency enable
- Bit\[4-2\]: rnglf_sel, low frequency clock select
- Bit\[11-5\]: rnghf_cfg, high frequency configuration

#### RNG_CRANA

- Description: rng control function description
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  |    23     | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| cr_anaen |     |     |     |     |     |     |     | cr_anavld |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: cr_anavld, noise source data valid
- Bit\[15-8\]: cr_anaen, noise source enable

#### RNG_POSTPROC

- Description: rng control function description
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0\]: cr_gen_en, additional input generate enable
- Bit\[1\]: cr_pfilter_en, partity filter enable, default 0
- Bit\[2\]: cr_hlthtest_en, health test enable, default 1
- Bit\[3\]: cr_drng_en, This matches the trng_drng_sel signal, trng/drng. 0/1, default 0
- Bit\[5-4\]: cr_postproc_opt
  - 00: LFSR
  - 01: Manual-AES128
  - 02: AUTO-AES128
- Bit\[11-6\]: cr_healthtest_len, healthtest 0/1 length, default 41
- Bit\[13-12\]: cr_gen_intval, generate interval option
- Bit\[15-14\]: cr_reseed_intval, Reseeding is the process of providing a new seed to the RNG. 11-00 from fast to slow reseed speed

#### RNG_OPT

- Description: rng control function description
- Address Offset: 0x000C
- Reset Value: 0x0000 0000

|     31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| opt_rngcnt |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: opt_rngcnt, Total number of random numbers that we are going to generate
- Bit\[16\]: opt_segsel, select which RNG segment we are going to use, we have RNGA and RNGB, default 1

#### RNG_SR

- Description: rng control function description
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|   31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| rngcnt |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: rngcnt, current status of how many random numbers that have been generated
- Bit\[23-16\]: sr_hlthtest_errcnt, accumulation of the healthtest error counts
- Bit\[24\]: sr_bufrdy, raw data buffer ready
- Bit\[25\]: sr_drng_reseed_req, For deterministic RNG, the internal state may become more predictable. This involves providing a new seed or additional entropy to refresh its internal state
- Bit\[28-26\]: buf_addr, raw data buffer

#### RNG_AR

- Description: rng control function description
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]:
  - write 0x5a to start
  - write 0xa5 to stop

#### RNG_FR

- Description: rng control function description
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:

#### RNG_DRPSZ

- Description: rng control function description
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:

#### RNG_DRGEN

- Description: rng control function description
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:

#### RNG_DRRESEED

- Description: rng control function description
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:

#### RNG_BUF

- Description: rng control function description
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:

#### RNG_CHAIN

- Description: rng control function description
- Address Offset: 0x0040
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[2-0\]:

## ALU (ALU)

### ALU Introduction

### ALU Registers

|   Addresses   | 0x4002 F000 |      |      |        |            |             |
|:-------------:|:-----------:|:----:|:----:|:------:|:----------:|:-----------:|
| Register Name |   Offset    | Size | Type | Access |  Default   | Description |
|  ALU_CRFUNC   |   0x0000    |  32  |  CR  |  R/W   | 0x00000000 |             |
|    ALU_AR     |   0x0004    |  32  |  AR  |  R/W   | 0x00000000 |             |
|  ALU_SRMFSM   |   0x0008    |  32  |  CR  |  R/W   | 0x00000000 |             |
|    ALU_FR     |   0x000C    |  32  |  CR  |  R/W   | 0x00000000 |             |
| ALU_CRDIVLEN  |   0x0010    |  32  |  CR  |  R/W   | 0x00000000 |             |
| ALU_SRDIVLEN  |   0x0014    |  32  |  CR  |  R/W   | 0x00000000 |             |
|    ALU_OPT    |   0x0018    |  32  |  CR  |  R/W   | 0x00000000 |             |
|  ALU_OPTLTX   |   0x001C    |  32  |  CR  |  R/W   | 0x00000000 |             |
|  ALU_SEGPTR1  |   0x0030    |  32  |  CR  |  R/W   | 0x00000000 |             |
|  ALU_SEGPTR2  |   0x0034    |  32  |  CR  |  R/W   | 0x00000000 |             |
|  ALU_SEGPTR3  |   0x0038    |  32  |  CR  |  R/W   | 0x00000000 |             |
|  ALU_SEGPTR4  |   0x003C    |  32  |  CR  |  R/W   | 0x00000000 |             |

#### ALU_CRFUNC

- Description: alu control function description
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]:
  - 0x01: AF_DIV
  - 0x02: AF_ADD
  - 0x03: AF_SUB
  - 0x10: AF_SFT
  - 0x11: AF_SFTW
  - 0x20: AF_BLG
  - 0x30: AF_BEX "

#### ALU_AR

- Description: alu control function description
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: 0x5a: start alu

#### ALU_SRMFSM

- Description: alu control function description
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[8\]: cr for add/sub
- Bit\[7-0\]: for debug or check status

#### ALU_FR

- Description: alu flags register
- Address Offset: 0x000C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[4\]: qs0 error
- Bit\[3\]: chnli done
- Bit\[2\]: chnlo done
- Bit\[1\]: alu done
- Bit\[0\]: mfsm done

#### ALU_CRDIVLEN

- Description: alu divisor / dividend len register
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-8\]: ds(divisor) length (in 64bit)
- Bit\[7-0\]: de(dividend)/alucomm length (in 64bit)

#### ALU_SRDIVLEN

- Description: alu quotient / remainder len register
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-8\]: rm(remainder) length (in 64bit)
- Bit\[7-0\]: qt(quotient) length (in 64bit)

#### ALU_OPT

- Description: alu control function description
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

|     31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Shift count |     |     |     |     |     |     |     | tt  |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit \[19\] word64 endian in whole length
- Bit \[18\] word32 endian invert in word64
- Bit \[17\] byte endian invert in word32
- Bit \[16\] bit endian invert in byte
- Bit \[15:8\] shift bit/word(64b) count
- Bit \[7:4\] tt, logic truth table:
  - bit\[7\]: AB = 11
  - bit\[6\]: AB = 01
  - bit\[5\]: AB =10
  - bit\[4\]: AB = 00
- Bit \[3\] shift roll enable
- Bit \[2\] shift left(1:left, 0:right)"

#### ALU_OPTLX

- Description: alu control function description
- Address Offset: 0x001C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7\]: Remainder little endian enable2
- Bit\[6\]: Result/Quotient little endian enable2
- Bit\[5\]: B/Divisor little endian enable2
- Bit\[4\]: A/Dividend little endian enable2
- Bit\[3\]: Remainder little endian enable
- Bit\[2\]: Result/Quotient little endian enable
- Bit\[1\]: B/Divisor little endian enable
- Bit\[0\]: A/Dividend little endian enable

#### ALU_SEGPRT1

- Description: pointer of Dividend Storage address(DE/A)
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  |   27    | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| segid |     |     |     | pointer |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[19-0\]: pointer of Dividend Storage address
  - segid (8bit) + pointer value(12bit)

#### ALU_SEGPRT2

- Description: pointer of Divisor Storage address(DS/B)
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  |   27    | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| segid |     |     |     | pointer |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[19-0\]: pointer of Divisor Storage address
  - segid (8bit) + pointer value(12bit)

#### ALU_SEGPRT3

- Description: pointer of Quotient Storage address(QT/Result)
- Address Offset: 0x0038
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  |   27    | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| segid |     |     |     | pointer |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[19-0\]: pointer of Quotient Storage address
  - segid (8bit) + pointer value(12bit)

#### ALU_SEGPRT4

- Description: pointer of Remainder Storage address(RM)
- Address Offset: 0x003C
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  |   27    | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| segid |     |     |     | pointer |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[19-0\]: pointer of Remainder Storage address
  - segid (8bit) + pointer value(12bit)
