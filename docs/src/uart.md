# Universal Asynchronous Receiver Transmitter (UART)

## UART Introduction

| UART Model Name |  Addresses  | NVIC IRQn | Description              |
|:---------------:|:-----------:|:---------:|:-------------------------|
|      UART0      | 0x5010 1000 |   64~67   | UART0 Register addresses |
|      UART1      | 0x5010 2000 |   68~71   | UART1 Register addresses |
|      UART2      | 0x5010 3000 |   72~75   | UART2 Register addresses |
|      UART3      | 0x5010 4000 |   76~79   | UART3 Register addresses |

## UART Main Features

- DMA /Polling/ Interrupt read data
- DMA send data
- 1/2 stop bit length
- 5/6/7/8 character bit length
- Parity bit generation and check
- The baudrate is equal to SOC_FREQ/CLKDIV (SETUP register)

## UART Interrupts

- Every UART module supports 4 interrupts:
  - s_rx_ch_events: DMA RX channel receives data full.
  - s_tx_ch_events: DMA TX channel finish sending data.
  - uart_rx_char_event: Data received in Polling mode.
  - uart_err_event: Error occurred when sending and receiving data.
- UART interrupts IRQn table:

|       | s_rx_ch_events | s_tx_ch_events | uart_rx_char_event | uart_err_event |
|-------|:--------------:|:--------------:|:------------------:|:--------------:|
| UART0 |       64       |       65       |         66         |       67       |
| UART1 |       68       |       69       |         70         |       71       |
| UART2 |       72       |       73       |         74         |       75       |
| UART3 |       76       |       77       |         78         |       79       |

## UART Registers

| Addresses | UARTX Register addresses |  |  |  |  |  |
|---|---|---|---|---|---|---|
| Register Name | Offset | Size | Type | Access | Default | Description |
| UART_RX_SADDR | 0x0000 | 32 | Config | R/W | 0x00000000 | RX buffer base address configuration register. |
| UART_RX_SIZE | 0x0004 | 32 | Config | R/W | 0x00000000 | RX buffer size configuration register. |
| UART_RX_CFG | 0x0008 | 32 | Config | R/W | 0x00000000 | RX stream configuration register. |
| UART_TX_SADDR | 0x0010 | 32 | Config | R/W | 0x00000000 | TX buffer base address configuration register. |
| UART_TX_SIZE | 0x0014 | 32 | Config | R/W | 0x00000000 | TX buffer size configuration register. |
| UART_TX_CFG | 0x0018 | 32 | Config | R/W | 0x00000000 | TX stream configuration register. |
| UART_STATUS | 0x0020 | 32 | Status | R | 0x00000000 | UART status register. |
| UART_SETUP | 0x0024 | 32 | Config | R/W | 0x00000000 | UART configuration register. |
| UART_ERROR | 0x0028 | 32 | Status | R | 0x00000000 | UART Error status |
| UART_IRQ_EN | 0x002C | 32 | Config | R/W | 0x00000000 | UART Read or Error<br>interrupt enable register. |
| UART_VALID | 0x0030 | 32 | Status | R | 0x00000000 | UART Read polling<br>data valid flag register. |
| UART_DATA | 0x0034 | 32 | Data | R | 0x00000000 | UART Read polling<br>data register. |

### UART_RX_SADDR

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

### UART_RX_SIZE

- Description: RX buffer size configuration register.
- Address Offset: 0x0004
- Reset Value: 0x0000 0000

| 31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|---------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| RX_SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: RX_SIZE (R/W) RX buffer size bitfield in bytes. (128kBytes maximum):
  - Read: returns remaining buffer size to transfer.
  - Write: sets buffer size.

### UART_RX_CFG

- Description: RX stream configuration register.
- Address Offset: 0x0008
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21      | 20  | 19  | 18  | 17  | 16        |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|-----|-----|-----|-----|-----------|
|      |     |     |     |     |     |     |     |     |     | PENDING | EN  |     |     |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5: PENDING (R) RX transfer pending in queue status flag:
  - 0: no pending transfer in the queue
  - 1: pending transfer in the queue
- Bit4: EN (R/W) RX channel enable and start transfer bitfield:
  - 0: disable
  - 1: enable and start the transfer

> This signal is used also to queue a transfer if one is already ongoing.

- Bit0 CONTINOUS (R/W) RX channel continuous mode bitfield:
  - 0: disabled
  - 1: enabled
- At the end of the buffer transfer, the uDMA reloads the address / buffer size and starts a new transfer.

### UART_TX_SADDR

- Description: TX buffer base address configuration register.
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

|    31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:--------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TX_SADDR |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: TX_SADDR (R/W) TX buffer base address bitfield:
  - Read: returns value of the buffer pointer until transfer is finished. Else returns 0
  - Write: sets TX buffer base address

### UART_TX_SIZE

- Description: TX buffer size configuration register.
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

| 31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|---------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|
| TX_SIZE |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[16-0\]: TX_SIZE (R/W) TX buffer size bitfield in bytes. (128kBytes maximum):
  - Read: returns remaining buffer size to transfer.
  - Write: sets buffer size.

### UART_TX_CFG

- Description: TX stream configuration register.
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21      | 20  | 19  | 18  | 17  | 16        |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|-----|-----|-----|-----|-----------|
| 　　 |     |     |     |     |     |     |     |     |     | PENDING | EN  |     |     |     | CONTINOUS |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit5 PENDING (R) TX transfer pending in queue status flag:
  - 0: no pending transfer in the queue
  - 1: pending transfer in the queue
- Bit4 EN (R/W) TX channel enable and start transfer bitfield:
  - 0: disable
  - 1: enable and start the transfer

> This signal is used also to queue a transfer if one is already ongoing.

- Bit0 CONTINOUS (R/W) TX channel continuous mode bitfield:
  - 0: disabled
  - 1: enabled
- At the end of the buffer transfer, the uDMA reloads the address / buffer size and starts a new transfer.

### UART_STATUS

- Description: UART status register.
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17      | 16      |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|---------|
| 　　 |     |     |     |     |     |     |     |     |     |     |     |     |     | RX_BUSY | TX_BUSY |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit1: RX_BUSY (R) RX busy status flag:
  - 0: no RX transfer on-going
  - 1: RX transfer on-going
- Bit0: TX_BUSY (R) TX busy status flag:
  - 0: no TX transfer on-going
  - 1: TX transfer on-going

### UART_SETUP

- Description: UART configuration register.
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| CLKDIV |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| 　　 |  |  |  |  |  | RX-ENA | TX-ENA |  |  | CLEAN_FIFO | POLLING_EN | STOP_BITS | BIT_LENGTH |  | PARITY_ENA |

- Bit\[31-16\]: CLKDIV (R/W) UART Clock divider configuration bitfield. The baudrate is equal to SOC_FREQ/CLKDIV.
- Bit9: RX_ENA (R/W) RX transceiver configuration bitfield:
  - 0: disabled
  - 1: enabled
- Bit8: TX_ENA (R/W) TX transceiver configuration bitfield:
  - 0: disabled
  - 1: enabled
- Bit5: CLEAN_FIFO (R/W) In all mode clean the RX fifo, set 1 then set 0 to realize a reset fifo:
  - 0: Stop Clean the RX FIFO.
  - 1: Clean the RX FIFO.
- Bit4: POLLING_EN (R/W) When in uart read, use polling method to read the data, read interrupt enable flag will be ignored:
  - 0: Do not using polling method to read data.
  - 1: Using polling method to read data. Interrupt enable flag will be ignored.
- Bit3: STOP_BITS (R/W) Stop bits length bitfield:
  - 0: 1 stop bit
  - 1: 2 stop bits
- Bit\[2-1\]: BIT_LENGTH (R/W) Character length bitfield:
  - 00: 5 bits
  - 01: 6 bits
  - 10: 7 bits
  - 11: 8 bits
- Bit0: PARITY_ENA (R/W) Even Parity bit generation and check configuration bitfield:
  - 0: disabled
  - 1: enabled

### UART_ERROR

- Description: UART Error status
- Address Offset: 0x0028
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17       | 16       |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|----------|----------|
| 　　 |     |     |     |     |     |     |     |     |     |     |     |     |     | 　parity | overflow |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit1: RX_ERR_PARITY (R) RX parity error status flag:
  - 0: no error
  - 1: RX parity error occurred
- Bit0: RX_ERR_OVERFLOW (R) RX overflow error status flag:
  - 0: no error
  - 1: RX overflow error occurred

### UART_IRQ_EN

- Description: UART Read or Error interrupt enable register.
- Address Offset: 0x002C
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17      | 16   |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|------|
| 　　 |     |     |     |     |     |     |     |     |     |     |     |     |     | 　error | 　rx |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit1: ERROR (R/W) Error interrupt in enable flag:
  - 0: Error IRQ disable
  - 1: Error IRQ enable
- Bit0: RX (R/W) Rx interrupt in enable flag:
  - 0: RX IRQ disable
  - 1: RX IRQ enable

### UART_VALID

- Description: UART Read polling data valid flag register.
- Address Offset: 0x0030
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16      |
|------|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|-----|---------|
| 　　 |     |     |     |     |     |     |     |     |     |     |     |     |     |     | 　ready |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit0: READY (R) Used only in RX polling method to indicate data is ready for read:
  - 0: Data is not ready to read
  - 1: Data is ready to read

### UART_DATA

- Description: UART Read polling data register.
- Address Offset: 0x0034
- Reset Value: 0x0000 0000

| 31   | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23   | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|------|-----|-----|-----|-----|-----|-----|-----|------|-----|-----|-----|-----|-----|-----|-----|
| 　　 |     |     |     |     |     |     |     | BYTE |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[7-0\]: BYTE (R) RX read data for polling or interrupt
