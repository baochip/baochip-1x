# Serial Peripheral Interface Slave (SPIS)

## SPIS Introduction

| SPI Model Name |  Addresses  | NVIC IRQn | Description              |
|:--------------:|:-----------:|:---------:|:-------------------------|
|     SPIS 0     | 0x5011 2000 |  132~135  | SPIS0 Register addresses |
|     SPIS 1     | 0x5011 3000 |  136~139  | SPIS1 Register addresses |

## SPIS Main Features

- DMA read or send data
- 2 channel RX/TX
- DMA buffer address pointer supports 8/16/32bit, 32bit(default)

## SPIS Interrupts

- Every SPIS module supports 3 interrupts:
  - s_rx_ch_events: DMA RX channel receives data full
  - s_tx_ch_events: DMA TX channel finish sending data
  - spis_eot: End of transfer.
- SPIS interrupts IRQn table:

|       | s_rx_ch_events | s_tx_ch_events | spis_eot |  /  |
|-------|:--------------:|:--------------:|:--------:|:---:|
| SPIS0 |      132       |      133       |   134    | 135 |
| SPIS1 |      136       |      137       |   138    | 139 |

## SPIS Registers

| Addresses | SPIS Register addresses |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| SIPS_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000 | RX buffer base address configuration register. |
| SIPS_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000 | RX buffer size configuration register. |
| SIPS \_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000000 | RX stream configuration register. |
| SIPS_TX_SADDR | 0x0010 | 32 | Config | R/W | 0x00000000 | TX buffer base address configuration register. |
| SIPS_TX_SIZE | 0x0014 | 32 | Config | R/W | 0x00000000 | TX buffer size configuration register. |
| SIPS_TX_CFG | 0x0018 | 32 | Config | R/W | 0x00000000 | TX stream configuration register. |
| SPIS_SETUP | 0x0020 | 32 | Config | R/W | 0x00000000 |  |
| SPIS_EOT_CNT | 0x0024 | 32 | Config | R/W | 0x00000000 |  |
| SPIS_IRQ_EN | 0x0028 | 32 | Config | R/W | 0x00000000 |  |
| SPIS_RXCNT | 0x002C | 32 | Config | R | 0x00000000 |  |
| SPIS_TXCNT | 0x0030 | 32 | Config | R | 0x00000000 |  |
| SPIS_DMCNT | 0x0034 | 32 | Config | R | 0x00000000 |  |

### SPIS_RX_SADDR

- Description: RX buffer base address configuration register.
- Address Offset: 0x0000
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| RX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: RX_SADDR (R/W) RX buffer base address bitfield:
  - Read: returns value of the buffer pointer until transfer is finished. Else returns 0
  - Write: sets RX buffer base address

### SPIS_RX_SIZE

- Description: RX buffer size configuration register.
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

| 31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|---------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| RX_SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: RX_SIZE (R/W) RX buffer size bitfield in bytes. (128kBytes maximum)
  - Read: returns remaining buffer size to transfer
  - Write: sets buffer size

### SPIS_RX_CFG

- Description: RX stream configuration register.
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21      | 20  | 19  | 18  | 17  | 16        |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|-----|-----|-----|-----|-----------|
| 　　 |     |     |     |     |     |     |     |     |     | PENDING | EN  |     |     |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: PENDING (R) RX transfer pending in queue status flag:
  - 0: no pending transfer in the queue
  - 1: pending transfer in the queue
- Bit4: EN (R/W) RX channel enable and start transfer bitfield:
  - 0: disable
  - 1: enable and start the transfer

> This signal is used also to queue a transfer if one is already ongoing.

- Bit0: CONTINOUS (R/W) RX channel continuous mode bitfield:
  - 0: disabled
  - 1: enabled

> At the end of the buffer transfer, the uDMA reloads the address / buffer size and starts a new transfer.

### SPIS_TX_SADDR

- Description: TX buffer base address configuration register.
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: TX_SADDR (R/W) TX buffer base address bitfield:
  - Read: returns value of the buffer pointer until transfer is finished. Else returns 0
  - -Write: sets TX buffer base address

### SPIS_TX_SIZE

- Description: TX buffer size configuration register.
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|---------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| TX_SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: TX_SIZE (R/W) TX buffer size bitfield in bytes. (128kBytes maximum)
  - Read: returns remaining buffer size to transfer
  - Write: sets buffer size

### SPIS_TX_CFG

- Description: TX stream configuration register.
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21      | 20  | 19  | 18  | 17  | 16        |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|-----|-----|-----|-----|-----------|
| 　　 |     |     |     |     |     |     |     |     |     | PENDING | EN  |     |     |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: PENDING (R) TX transfer pending in queue status flag:
  - 0: no pending transfer in the queue
  - 1: pending transfer in the queue
- Bit4: EN (R/W) TX channel enable and start transfer bitfield:
  - 0: disable
  - 1: enable and start the transfer

> This signal is used also to queue a transfer if one is already ongoing.

- Bit0: CONTINOUS (R/W) TX channel continuous mode bitfield:
  - 0: disabled
  - 1: enabled

> At the end of the buffer transfer, the uDMA reloads the address / buffer size and starts a new transfer.

### SPIS_SETUP

- Description: SPIS setup configuration register.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17   | 16   |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|------|------|
| 　　 |     |     |     |     |     |     |     |     |     |     |     |     |     | CPHL | CPOL |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit1: CPHL (W): Sets the clock phase:
  - 0: Sampling at the first transition edge of Clock
  - 1: Sampling at the second transition edge of Clock
- Bit0: CPOL (W): Sets the clock polarity
  - 0: Clock IDLE is at low
  - 1: Clock IDLE is at high

### SPIS_EOT_CNT

- Description: SPIS EOT data byte number register writable
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31      | 30  | 29  | 28  | 27  |     | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|---------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| EOT_CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: EOT_CNT (W/R)
  - Read: returns EOT data byte number

### SPIS_IRQ_EN

- Description: SIMS EOT interrupt Enable.
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| 　　 |     |     |     |     |     |     |     |     |     |     |     |     |     |     | EN  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: EN (W) SPIS EOT Interrupt Enable:
  - 0: disable
  - 1: enable

### SPIS_RXCNT

- Description: SPIS Receive data byte number register.
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|--------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| RX_CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: RX_CNT (R)
  - Read: returns receive data byte number

### SPIS_TXCNT

- Description: SPIS transmitted data byte number register
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|--------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| TX_CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: TX_CNT (R)
  - Read: returns transmitted data byte number

### SPIS_DMCNT

- Description: SPIS dummy data byte number register.
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31     | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|--------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| DM_CNT |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: DM_CNT (R)
  - Read: returns dummy data byte number
