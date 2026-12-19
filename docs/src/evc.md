# EVC

## EVC Introduction

![EVC block diagram](images/evc-block-diagram.png)

## EVC Main Features

- Each event can be triggered by any of the 240 IRQs.
- 8 sources of events for M7 WFE.
- 8 sources of events for UDMA interface(spim and i2c)
- 2 sources of events for ATimer.

## EVC Registers

| Addresses | 0x4004 4000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| CM7_EVSEL0 | 0x0000 | 32 | CR | R/W | 0x00000000 | set the IRQ number for each event. |
| CM7_EVSEL1 | 0x0004 | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVSEL2 | 0x0008 | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVSEL3 | 0x000C | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVSEL4 | 0x0010 | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVSEL5 | 0x0014 | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVSEL6 | 0x0018 | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVSEL7 | 0x001C | 32 | CR | R/W | 0x00000000 |  |
| CM7_EVEN | 0x0020 | 32 | CR | R/W | 0x00000000 | events enable CR |
| CM7_EVFR | 0x0024 | 32 | FR | R/W | 0x00000000 | the events FR |
| TMR_EVSEL | 0x0030 | 32 | CR | R/W | 0x00000000 | Atimer event selection |
| TMR_EVEN | 0x0034 | 32 | CR | R/W | 0x00000000 | Atimer event enable |
| IF_EVEN0 | 0x0040 | 32 | CR | R/W | 0x00000000 | event enable for udma |
| IF_EVEN1 | 0x0044 | 32 | CR | R/W | 0x00000000 |  |
| IF_EVEN2 | 0x0048 | 32 | CR | R/W | 0x00000000 |  |
| IF_EVEN3 | 0x004C | 32 | CR | R/W | 0x00000000 |  |
| IF_EVEN4 | 0x0050 | 32 | CR | R/W | 0x00000000 |  |
| IF_EVEN5 | 0x0054 | 32 | CR | R/W | 0x00000000 |  |
| IF_EVEN6 | 0x0058 | 32 | CR | R/W | 0x00000000 |  |
| IF_EVEN7 | 0x005C | 32 | CR | R/W | 0x00000000 |  |
| IF_EVERR_FR0 | 0x0060 | 32 | FR | R/W | 0x00000000 | FR of event error for udma |
| IF_EVERR_FR1 | 0x0064 | 32 | FR | R/W | 0x00000000 |  |
| IF_EVERR_FR2 | 0x0068 | 32 | FR | R/W | 0x00000000 |  |
| IF_EVERR_FR3 | 0x006C | 32 | FR | R/W | 0x00000000 |  |
| IF_EVERR_FR4 | 0x0070 | 32 | FR | R/W | 0x00000000 |  |
| IF_EVERR_FR5 | 0x0074 | 32 | FR | R/W | 0x00000000 |  |
| IF_EVERR_FR6 | 0x0078 | 32 | FR | R/W | 0x00000000 |  |
| IF_EVERR_FR7 | 0x007C | 32 | FR | R/W | 0x00000000 |  |
| CM7_ERRFR | 0x0080 | 32 | FR | R/W | 0x00000000 | Error Flag for CM7 |
| CM7_ERRCR | 0x0084 | 32 | CR | R/W | 0x00000000 | Error enable for CM7 |
| RRC_EVSEL0 | 0x0090 | 32 | CR | R/W | 0x00000000 | set the IRQ number for rrc event. |
| RRC_EVSEL1 | 0x0094 | 32 | CR | R/W | 0x00000000 |  |
| RRC_EVSEL2 | 0x0098 | 32 | CR | R/W | 0x00000000 |  |
| RRC_EVSEL3 | 0x009C | 32 | CR | R/W | 0x00000000 |  |
| RRC_EVEN | 0x00A0 | 32 | CR | R/W | 0x00000000 | rrc event enable CR |

### CM7_EVSELx

- Description: WFE Instruction Event Relate IRQn Configuration Register
- Address Offset: 0x0000+(4\*X), where: X is 0, 1, 2, 3,4,5,6,7
- Reset Value: 0x0000 0000

|  31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| IRQn |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|  15  | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| IRQn |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: Set the IRQ number for each event.

### CM7_EVEN

- Description: CM7_EVSELx Enable Control Register
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: 1-CM7_EVSEL0 Enable
- Bit1: 1-CM7_EVSEL1 Enable
- Bit2: 1-CM7_EVSEL2 Enable
- Bit3: 1-CM7_EVSEL3 Enable
- Bit4: 1-CM7_EVSEL4 Enable
- Bit5: 1-CM7_EVSEL5 Enable
- Bit6: 1-CM7_EVSEL6 Enable
- Bit7: 1-CM7_EVSEL7 Enable

### CM7_EVFR

- Description: CM7_EVSELx Event Flag Register
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: 1-CM7_EVSEL0 Event Flag
- Bit1: 1-CM7_EVSEL1 Event Flag
- Bit2: 1-CM7_EVSEL2 Event Flag
- Bit3: 1-CM7_EVSEL3 Event Flag
- Bit4: 1-CM7_EVSEL4 Event Flag
- Bit5: 1-CM7_EVSEL5 Event Flag
- Bit6: 1-CM7_EVSEL6 Event Flag
- Bit7: 1-CM7_EVSEL7 Event Flag

### CM7_ERRFR

- Description: CM7_EVSELx Event Error Flag Register
- Address Offset: 0x0080
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15:0\]: Error enable for CM7, the enabled error will lead the NMI of M7. (error source not defined yet)

### TMR_EVSEL

- Description: ATIMER Event to select event source Configuration Register
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23   | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| EVEN1 |     |     |     |     |     |     |     | EVENT0 |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: Event 0 is for low level
- Bit\[15-8\]: Event1, is for high level

### TMR_EVEN

- Description: ATIMER Event Control Register
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     | ev1 | ev0 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[1-0\]: Event0, Event1 enable

### IF_EVENx

- Description: Event For Udma Relate IRQn Configuration Register
- Address Offset: 0x0040+(4\*X), where: X is 0, 1, 2, 3,4,5,6,7
- Reset Value: 0x0000 0000

|  31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| IRQn |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|  15  | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| IRQn |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: Set the IRQ number for each event

### IF_EVERR_FRx

- Description: Event For Udma Relate IRQn Configuration Register
- Address Offset: 0x0060+(4\*X), where: X is 0, 1, 2, 3,4,5,6,7
- Reset Value: 0x0000 0000

|  31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-----:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Everr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|  15   | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| Everr |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: FR of event error for udma

### RRC_EVSELx

- Description: Event For RRC Relate IRQn Configuration Register
- Address Offset: 0x0090+(4\*X), where: X is 0, 1, 2, 3
- Reset Value: 0x0000 0000

|   31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  |   23   | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| event3 |     |     |     |     |     |     |     | event2 |     |     |     |     |     |     |     |
|   15   | 14  | 13  | 12  | 11  | 10  |  9  |  8  |   7    |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| event1 |     |     |     |     |     |     |     | event0 |     |     |     |     |     |     |     |

- Bit\[31-24\]: event3 for rrc
- Bit\[23-16\]: event2 for rrc
- Bit\[15-8\]: event1 for rrc
- Bit\[7-0\]: event0 for rrc
- Event ID Sequence
  - RRC_EVSEL0: event3~event0
  - RRC_EVSEL1: event7~event4
  - RRC_EVSEL2: event11~event8
  - RRC_EVSEL3: event15~event11

### RRC_EVEN

- Description: RRC_EVENTx Enable Control Register
- Address Offset: 0x00A0
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: 1- Event0 Enable
- Bit1: 1- Event1 Enable
- Bit2: 1- Event2 Enable
- Bit3: 1- Event3 Enable
- Bit4: 1- Event4 Enable
- Bit5: 1- Event5 Enable
- Bit6: 1- Event6 Enable
- Bit7: 1- Event7 Enable
- Bit8: 1- Event8 Enable
- Bit9: 1- Event9 Enable
- Bit10: 1- Event10 Enable
- Bit11: 1- Event11 Enable
- Bit12: 1- Event12 Enable
- Bit13: 1- Event13 Enable
- Bit14: 1- Event14 Enable
- Bit15: 1- Event15 Enable
