# QFC Interface

## QFC Interface Introduction

The QFC is a specialized communication interface targeting single, dual, quad or octal SPI Flash memories. It can operate in any of the two following modes:

- **Command mode**: all the operations are performed using the QUADSPI registers.
- **Execute in place (XIP) mode**: the external Flash memory is mapped to the device address space and is seen by the system as if it was an internal memory. it is a method of executing programs directly from long-term storage rather than copying it into RAM.

## QFC Interface Main Features

- Full Flash with SPI Master Functionality
- XIP Mode - eXecute In-Place, where core allows direct access to flash memory from SOC Slave interface
- Supports single, dual, quad and octal serial data lines
- Serial clock with programmable polarity and phase
- Supports LSB or MSB mode
- Supports flexible Serial clock generation
- Full duplex and half duplex operation
- Supports any kind of SPI transactions to access any kind of SPI slave device
- Thresholds to generate interrupt
- Software and Hardware Reset
- Configurable Transmit/Receive Data FIFO

## QFC Interface Interrupts

**QFC_CSR_IRQ_ENABLE \[Offset 0x0224\]**: For interrupt signal, Firmware needs to write interrupt enable register, to set ‘1’ in required fields. Once IRQ Enable register is set, QFC module will asserts irq to indicate corresponding interrupt occurrence in **QFC_CSR_IRQ_STATUS \[Offset 0x0228\]** register.

**IRQ number is 16.**

## QFC Functional Description

### QFC Pins

| Signal name | Signal type          | Description              |
|:------------|:---------------------|:-------------------------|
| RSTn        | Digital output       |                          |
| RSTD2Hn     | Digital output       |                          |
| INTn        | Digital input        |                          |
| RFU         |                      |                          |
| SCKP        | Digital output       | Clock                    |
| SCKN        | Digital output       |                          |
| RWDS        | Digital input        |                          |
| NCS0        | Digital output       | Chip select (active low) |
| NCS1        | Digital output       | Chip select (active low) |
| D7          | Digital input/output | IO                       |
| D6          | Digital input/output | IO                       |
| D5          | Digital input/output | IO                       |
| D4          | Digital input/output | IO                       |
| D3          | Digital input/output | IO                       |
| D2          | Digital input/output | IO                       |
| D1          | Digital input/output | IO                       |
| D0          | Digital input/output | IO                       |

### QFC Command Sequence

The QFC communicates with the Flash memory using commands. Each command can include 5 phases: instruction, address, alternate byte, dummy, data. Any of these phases can be configured to be skipped, but at least one of the instruction, address, alternate byte, or data phase must be present.

NCS falls before the start of each command and rises again after each command finishes.

![QFC command sequence timing diagram](images/qfc-command-sequence.png)

**NOTES:**

**Alternate-bytes phase:** the alternate-bytes phase can be skipped, and the command sequence proceeds directly to the next phase, if any

### QFC Signal Interface Protocol Modes

**Single SPI mode**

Legacy SPI mode allows just a single bit to be sent/received serially. In this mode, data is sent to the Flash memory over the SO signal (whose I/O shared with IO0).

Data received from the Flash memory arrives via SI (whose I/O shared with IO1).

**Dual SPI mode**

In dual SPI mode, two bits are sent/received simultaneously over the IO0/IO1 signals.

**Quad SPI mode**

In quad SPI mode, four bits are sent/received simultaneously over the IO0/IO1/IO2/IO3 signals.

**Octal SPI mode**

Octal SPI is the serial synchronous communication protocol developed by Macronix Flash memory.

Supports Serial Flash Discoverable Parameters (SFDP) mode.

Supports 11-wire Slave interface.

Supports data width up to 8 bits.

**SDR mode**

By default, the DDRM bit is 0 and the QFC operates in single data rate (SDR) mode.

In SDR mode, when the QFC is driving the IO0/SO, IO1, IO2, IO3 signals, these signals transition only with the falling edge of CLK.

**DDR mode**

When the DDRM bit is set to 1, the QFC operates in double data rate (DDR) mode.

In DDR mode, when the QFC is driving the IO0/SO, IO1, IO2, IO3 signals in the address/alternate-byte/data phases, a bit is sent on each of the falling and rising edges of CLK.

The instruction phase is not affected by DDRM. The instruction is always sent using CLK’s falling edge.

When receiving data in DDR mode, the QFC assumes that the Flash memories also

send the data using both rising and falling CLK edges.

![QFC signal interface protocol modes diagram](images/qfc-signal-interface-protocol-modes-1.png)

**Dual-flash mode**

the QFC is in dual-flash mode, where two external quad SPI Flash memories (FLASH 1 and FLASH 2) are used in order to send/receive 8 bits (or 16 bits in DDR mode) every cycle, effectively doubling the throughput as well as the capacity.

Each of the Flash memories use the same CLK and optionally the same nCS signals, but each have separate IO0, IO1, IO2, and IO3 signals.

Dual-flash mode can be used in conjunction with single-bit, dual-bit, and quad-bit modes, as well as with either SDR or DDR mode.

![QFC signal interface protocol modes (dual-flash) diagram](images/qfc-signal-interface-protocol-modes-2.png)

### QFC SPI Basic Timing Mode

| Mode | Polarity | Phase | Sampling of data |
|---|---|---|---|
| Mode 0 | 0 | 0 | ![QFC SPI mode 0 timing diagram](images/qfc-spi-mode-0-timing.png) |
| Mode 1 | 0 | 1 | ![QFC SPI mode 1 timing diagram](images/qfc-spi-mode-1-timing.png) |
| Mode 2 | 1 | 0 | ![QFC SPI mode 2 timing diagram](images/qfc-spi-mode-2-timing.png) |
| Mode 3 | 1 | 1 | ![QFC SPI mode 3 timing diagram](images/qfc-spi-mode-3-timing.png) |

Notes:

W25Q138 Support mode 0, 3

### QFC Mode of Operation of SPI Controller

- STANDARD （Motorola (default) ,TI ,National ）
- HYPERBUS

### QFC SPI Lane Mode

- SPI lane mode for instruction
- SPI lane mode for address bytes
- SPI lane mode for data bytes
- SPI lane mode:
  - Single Lane mode
  - Dual Lane mode
  - Quad Lane mode
  - Octal Lane mode (or HyperBus SPI, DQS signal)

## QFC Software Programming

### Initialization

After power up or before triggering any transaction, QFC module has to be initialized to perform various transactions. the following sections will configure QFC_CSR_CTRL \[offset 0x200\]

- CTRL_ENABLE 1 spi master,0 spi
- CTRL_CLK_POLARITY SCK polarity from IDLE State
- CTRL_CLK_PHASE SPI clock phase
- CTRL_WIDTH SPI data lane mode
- CTRL_ICG 0x01 Inter command gap
- CTRL_MODE 0x 00, STANDARD, 0x 01 HYPERBUS
- CTRL_WP 0 quad mode not needed
- CTRL_HOLD 0 quad mode not needed

If we need interrupts, we configure QFC_CSR_IRQ_ENABLE.

### Command Mode

#### Command FIFO Structure

This section describes the structure of command FIFO and how to load data into command FIFO.

| Command FIFO Datawidth – 19 Bits |        |            |          |         |         |
|---|---|---|---|---|---|
|            \[18:16\]             | \[15\] | \[14:12\]  | \[11:4\] |  \[3\]  | \[2:0\] |
|            SIDE_BAND             |  DDR   | Data Width |  Length  | End bit | Opcode  |

**Bit \[2:0\] - OPCODE**

> This bit \[2:0\] determines the SPI command whether it needs to send data from Master to Slave (or) Slave to Master.

| Opcode value |   Field    |                Description                 |
|---|---|---|
|    3‟b000    |   WRITE    |    Drive the data from Master to Slave     |
|    3‟b001    |    READ    |         Sample the data from Slave         |
|    3‟b010    | WRITE_READ | Concurrent transaction both write and read |
|    3‟b011    |    NOP     |      No operation, Dummy Clock cycles      |
|    3‟b100    |   PAUSE    |               Pause command                |

**Bit \[3\] - End Bit**

> This bit controls the command, when to complete the transaction. If have multiple command loaded into FIFO, we need to set the last command end bit as 1 and previous command end bit are as 0.

**Bit \[11:4\] - Length**

> This bit holds the number of bits to drive or sample the data via bus. It is a zero based count for WRITE/READ/WRITE_READ opcode and its is one based count for NOP/PAUSE opcode.
>
> For NOP, length determines how many dummy clock need to send.
>
> For PAUSE, length determines how many times need to pause clock.

**Bit \[14:12\] - DATA_WIDTH**

> This bit holds the data width of SPI command for transaction.

| Data width |     Lane Mode     |
|---|---|
|   3‟b000   |      Single       |
|   3‟b001   |       Dual        |
|   3‟b010   |       Quad        |
|   3‟b011   |       Octal       |
|   3‟b100   | Default lane mode |

> When default lane mode is configured in command FIFO field, it process the command with data width configured in CONTROL register.

**Bit \[15\] - DDR**

> This bit helps whether command to be initiate in DDR or SDR mode.
>
> When writing 1 to this bit, command operates in DDR mode.
>
> When writing 0 to this bit, command operates in SDR mode.

**Bit \[18:16\] - SIDE_BAND**

> This bit control whether SPI need to use side band signal or not.
>
> When writing 0 to this bit field, no side band signal was used.
>
> When writing 1 to this bit field, DQs side band signal was used to sample the read data bytes.

#### Program Single Command in CMD FIFO

Below diagrams shows the structure of command data, need to be load in Command FIFO for single command.

| Command FIFO Datawidth – 19 Bits |        |            |          |         |         |
|---|---|---|---|---|---|
|            \[18:16\]             | \[15\] | \[14:12\]  | \[11:4\] |  \[3\]  | \[2:0\] |
|            SIDE_BAND             |  DDR   | Data Width |  Length  | End bit | Opcode  |

- OPCODE - Opcode has loaded as WRITE (or) READ (or) WRITE_READ
- END_BIT - Load end bit 1
- LENGTH - Length of bits to drive or sample.
- DATA_WIDTH - Lane mode for the command
- DDR - Whether the data has to be transfer in DDR or SDR mode.
- SIDE_BAND - Whether SPI need to use Side band signal or not.

#### Program Multiple Command in CMD FIFO

Below diagrams shows the structure of command data, need to be load in Command FIFO for Multiple command.

| Command FIFO Datawidth-19 Bits |  |  |  |  |  | CMD |
|:---|:---|:---|:---|:---|:---|:---|
| \[18:16\] | \[15\] | \[14:12\] | \[11:4\] | \[3\] | \[2:0\] |  |
| SIDE_BAND | DDR | Data Width | Length | End bit(1) | Opcode | Last CMD |
| SIDE_BAND | DDR | Data Width | Length | End bit(0) | Opcode | CMD n |
| SIDE_BAND | DDR | Data Width | Length | End bit(0) | Opcode | CMD 1 |
| SIDE_BAND | DDR | Data Width | Length | End bit(0) | Opcode | CMD 0 |

OPCODE - Opcode has been loaded based on device frame as WRITE (or) READ (or) WRITE_READ (or) NOP (or) PAUSE.

- END_BIT - Load end bit 1 at last command.
- LENGTH - Length of bits to drive or sample.
- DATA_WIDTH - Lane mode for the command.
- DDR - Whether the data has to be transfer in DDR or SDR mode. If we have enabled the DDR bit in CMD 1, CMD 1 drives data in DDR mode.
- SIDE_BAND - Whether SPI need to use Side band signal or not.

Note: Firmware need to configure the data into respective FIFO‟s and QFC process the command.

- When doing SOC Write with address as QFC_CSR_CMD_FIFO offset \[0x0238\], data get pushed into Command FIFO.
- When doing SOC Write with address as QFC_CSR_TX_FIFO offset \[0x0230\], data get pushed into Transmit FIFO.
- When doing SOC Read with address as QFC_CSR_RX_FIFO offset \[0x0234\], data get poped from Receive FIFO and drive into SoC output data port.

#### SPI Command

- **SPI WRITE COMMAND**

> To initiate SPI write command, we need to program command header bytes in CMD FIFO and transmit write data bytes are in TX FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.

- In Index **\[2:0\]**, we need to load command opcode as “WRITE”.
- In Index **\[3\]**, we need to load end bit to complete the transaction.
- In Index **\[11:4\]**, we need to load the length of bits to transfer
- In Index **\[14:12\]**, we need to load SPI data transfer width as
- **TX FIFO**

> In TX FIFO, we need to load the transmit data bytes with respect to length of bits to transfer.

|  \[31:24\]  |  \[23:16\]  |  \[15:0\]   |   \[7:0\]   |
|---|---|---|---|
| Data byte 8 | Data byte 7 | Data byte 6 | Data byte 5 |
| Data byte 4 | Data byte 3 | Data byte 2 | Data byte 1 |

> After loading all data‟s into respective FIFO, command can be initiated by writing appropriate value to CMD_CTRL Register.

- **SPI READ COMMAND**

> To initiate SPI read command, we need to program command header bytes in CMD FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.
>
> After loading all data‟s into respective FIFO, command can be initiated by writing appropriate value to CMD_CTRL Register.

- **RX FIFO**

|  \[31:24\]  |  \[23:16\]  |  \[15:0\]   |   \[7:0\]   |
|---|---|---|---|
| Data byte 8 | Data byte 7 | Data byte 6 | Data byte 5 |
| Data byte 4 | Data byte 3 | Data byte 2 | Data byte 1 |

- **SPI WRITE_READ COMMAND**

> To initiate SPI write_read command, we need to program command header bytes in CMD FIFO and transmit write data bytes are in TX FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.

- **TX FIFO**

> In TX FIFO, we need to load the transmit data bytes with respect to length of bits to transfer.

- **RX FIFO**
- **SPI WRITE WITH PAUSE COMMAND**

> To initiate SPI write with pause command, we need to program command header bytes in CMD FIFO and transmit write data bytes are in TX FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.

| \[18:16\] | \[15\] | \[14:12\]  | \[11:4\] | \[3\]      | \[2:0\]       | CMD   |
|-----------|--------|------------|----------|------------|---------------|-------|
| SIDE_BAND | DDR    | Data Width | Length   | End bit(1) | Opcode(PAUSE) | CMD 1 |
| SIDE_BAND | DDR    | Data Width | Length   | End bit(0) | Opcode(WRITE) | CMD 0 |

- CMD 0 : WRITE COMMAND
  - In Index \[2:0\], we need to load command opcode as “WRITE”.
  - In Index \[3\], we need to load end bit as „0‟, we have more commands in FIFO to complete.
- CMD 1 : PAUSE COMMAND
  - In Index \[2:0\], we need to load command opcode as “PAUSE”.
  - In Index \[3\], we need to load end bit as „1‟, we have loaded PAUSE command as last command for transaction.
  - In Index \[11:4\], we need to load the length, based on value the SPI has been paused. For PAUSE command length field is 1 based count.
  - In Index \[18:12\] - Reserved for PAUSE command
- **TX FIFO :**

> In TX FIFO, we need to load the transmit data bytes with respect to length of bits to transfer.
>
> After loading all data‟s into respective FIFO, command can be initiated by writing appropriate value to CMD_CTRL Register.

- **SPI READ WITH PAUSE COMMAND**

> To initiate SPI read with pause command, we need to program command header bytes in CMD FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.

| \[18:16\] | \[15\] | \[14:12\]  | \[11:4\] | \[3\]      | \[2:0\]       | CMD   |
|-----------|--------|------------|----------|------------|---------------|-------|
| SIDE_BAND | DDR    | Data Width | Length   | End bit(1) | Opcode(PAUSE) | CMD 1 |
| SIDE_BAND | DDR    | Data Width | Length   | End bit(0) | Opcode(WRITE) | CMD 0 |

> After loading all data‟s into respective FIFO, command can be initiated by writing appropriate value to CMD_CTRL Register.

- **SPI WRITE WITH NOP COMMAND**

> To initiate SPI write with NOP (No Operation – Dummy clocks) command, we need to program command header bytes in CMD FIFO and transmit write data bytes are in TX FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.

| \[18:16\] | \[15\] | \[14:12\]  | \[11:4\] | \[3\]      | \[2:0\]       | CMD   |
|-----------|--------|------------|----------|------------|---------------|-------|
| SIDE_BAND | DDR    | Data Width | Length   | End bit(1) | Opcode(NOP)   | CMD 1 |
| SIDE_BAND | DDR    | Data Width | Length   | End bit(0) | Opcode(WRITE) | CMD 0 |

- **TX FIFO**

> In TX FIFO, we need to load the transmit data bytes with respect to length of bits to transfer.
>
> Note: We can initiate multiple write commands by load command into FIFO.
>
> For example, we can initiate as {WRITE,WRITE,PAUSE,WRITE} command.

- **SPI READ WITH NOP COMMAND**

> To initiate SPI read with NOP (No operation - Dummy clock cycles) command, we need to program command header bytes in CMD FIFO.

- **CMD FIFO**

> In Command FIFO, we need to load the command header bytes as opcode, end bit, SPI data width, length of bits to transfer and DDR mode.

| \[18:16\] | \[15\] | \[14:12\]  | \[11:4\] | \[3\]      | \[2:0\]      | CMD   |
|-----------|--------|------------|----------|------------|--------------|-------|
| SIDE_BAND | DDR    | Data Width | Length   | End bit(1) | Opcode(NOP)  | CMD 1 |
| SIDE_BAND | DDR    | Data Width | Length   | End bit(0) | Opcode(READ) | CMD 0 |

> After loading all data‟s into respective FIFO, command can be initiated by writing appropriate value to CMD_CTRL Register

#### Programming Flow

The Command Data is loaded into this register before being transmitted. Software needs to write this register to populate the data for Transmit command. For example, if n’ command needs to initiate, then it has to be written ‘n’ times.

The following is the simple steps which helps the user to program back to back write and read serial data transfer.

- QFC_CSR_FIFO_FLUSH
- QFC_CSR_CMD_FIFO
- QFC_CSR_TX_FIFO
- QFC_CSR_RX_FIFO
- QFC_CSR_CMD_CTRL

### XIP/AIP Mode

This section shows the programming flow of XIP/AIP Mode (Both Write and Read). The following sections will describe the XIP/AIP mode transfers in step by step process. Firstly, we need to configure register to initiate XIP/AIP transfer by write and read to/from the flash device.

- **QFC_XIP_ADDRMODE \[offset 0x010\]:**

> XIP/AIP - Address mode
>
> **2‟d2** - 3 Byte address for w25Q128

- **QFC_XIP_OPCODE \[offset 0x014\]:**

> XIP/AIP -Read opcode (instruction), refer to spi command

- Read data 0x03
- Fast read 0x0B
- Fast read Dual output 0x3B
- Fast read Quad output 0x6B

> AIP -Write opcode (instruction), refer to spi command

- **QFC_XIP_WIDTH \[offset 0x018\]:**

> XIP/AIP - Mode of transfer width

- Bit \[1:0\] – SPI lane mode for instruction 2’b00 w25Q128, Single
- Bit \[3:2\] – SPI lane mode for address bytes 2’b00 w25Q128, Single
- Bit \[5:4\] – SPI lane mode for data bytes 2’b02 w25Q128, Quad
- **QFC_XIP_SSL \[offset 0x01C\]:**

> XIP/AIP - SPI Slave select configuration

- **QFC_XIP_DUMCYCS \[offset 0x020\]:**

> XIP/AIP -Write Dummy cycles configuration 1d8 w25Q128 8 clock
>
> XIP/AIP -Read Dummy cycles configuration 1d8 w25Q128 8 clock

- **QFC_XIP_CFG \[offset 0x024\]:**
  - Prescaler value for Serial clock
  - Clock phase in XIP mode, why not set Clock polarity?
  - LSB drive first 0, W25Q128, MSB
  - Side band 0, only on Octal SPI
  - DDR control mode 0 w25Q128 not supported

## QFC Interface Registers

| Addresses | 0x4001 0000 |  |  |  |  |  |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Register Name | Offset | Size | Type | Access | Default | Description |
| QFC_IO | 0x0000 | 32 | CR | W/R | 0x000000FE |  |
| QFC_AR | 0x0004 | 32 | AR | W | 0x00000000 |  |
| QFC_IODRV | 0x0008 | 32 | CR | W/R | 0x00000000 |  |
| QFC_XIP_ADDRMODE | 0x0010 | 32 | CR | W/R | 0x00000000 |  |
| QFC_XIP_OPCODE | 0x0014 | 32 | CR | W/R | 0x00000000 |  |
| QFC_XIP_WIDTH | 0x0018 | 32 | CR | W/R | 0x00000000 |  |
| QFC_XIP_SSEL | 0x001C | 32 | CR | W/R | 0x00000000 |  |
| QFC_XIP_DUMCYCS | 0x0020 | 32 | CR | W/R | 0x00000000 |  |
| QFC_XIP_CFG | 0x0024 | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_CTRL | 0x0200 | 32 | CR | W/R | 0x00000000 | Control register |
| QFC_CSR_CMD_CTRL | 0x0204 | 32 | CR | W/R | 0x00000100 |  |
| QFC_CSR_FIFO_FLUSH | 0x0208 | 32 | CR | W/R | 0x00000000 | The Register to flush FIFO's |
| QFC_CSR_FIFO_THRESHOLD | 0x020C | 32 | CR | W/R | 0x00000000 | holds the threshold value for Command FIFO |
| QFC_CSR_DATA_FIFO_STATUS | 0x0210 | 32 | SR | R | 0xA8202080 |  |
| QFC_CSR_CMD_FIFO_STATUS | 0x0214 | 32 | SR | R | 0x00002820 |  |
| QFC_CSR_IRQ_ENABLE | 0x0218 | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_IRQ_STATUS | 0x021C | 32 | SR | R | 0x00000000 |  |
| QFC_CSR_IRQ_ENABLE_2 | 0x0220 | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_IRQ_STATUS_2 | 0x0224 | 32 | SR | R | 0x00000000 |  |
| QFC_CSR_TX_FIFO | 0x0228 | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_RX_FIFO | 0x022C | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_CMD_FIFO | 0x0230 | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_SOC_SLV_TIMEOUT | 0x0234 | 32 | CR | W/R | 0x00000000 |  |
| QFC_CSR_RESET_CONFIG | 0x0238 | 32 | CR | W/R | 0x00000000 |  |

### QFC_IO

- Description: QFC IO Register
- Address Offset: 0x0000
- Reset Value: 0x0000 00FE

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  |  23  |  22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:----:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     | rstm | rsts | int | sck | dqs | ss  | sio | en  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- bit7: qfcio_pu_rstm,
- bit6: qfcio_pu_rsts,
- bit5: qfcio_pu_int,
- bit4: qfcio_pu_sck,
- bit3: qfcio_pu_dqs,
- bit2: qfcio_pu_ss,
- bit1: qfcio_pu_sio
- bit 0: qfcio_enable

### QFC_AR

- Description: QFC AR Register
- Address Offset: 0x0004
- Reset Value: 0x0000 00FE

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| AR  |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- write 0x5A to reset qfc

### QFC_IODRV

- Description: QFC IODRV Register
- Address Offset: 0x0008
- Reset Value: 0x0000 00000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     | rst |     | int |     | sio |     | ss  |     | qds |     | sck |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- bit\[1-0\]: QFC_SCK DRV SEL
- bit\[3-2\]: QFC_QDS DRV SEL
- bit\[5-4\]: QFC_SS DRV SEL
- bit\[7-6\]: QFC_SIO DRV SEL
- bit\[9-8\]: QFC_INT DRV SEL
- bit\[11-10\]: QFC_RST DRV SEL

### QFC_XIP_ADDRMODE

- Description : QFC XIP address mode Register
- Address Offset: 0x0010
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  |  17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     |     | mode |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0-1\]: address mode
  - 00: 1 Byte address
  - 01: 2 Byte address
  - 10: 3 Byte address
  - 11: 4 Byte address

### QFC_XIP_OPCODE

- Description: QFC XIP read and write opcode Register
- Address Offset: 0x0014
- Reset Value: 0x0000 0000

|      31      | 30  | 29  | 28  | 27  | 26  | 25  | 24  |       23        | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| Read opcode  |     |     |     |     |     |     |     | Read opcode ex  |     |     |     |     |     |     |     |
|      15      | 14  | 13  | 12  | 11  | 10  |  9  |  8  |        7        |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| Write opcode |     |     |     |     |     |     |     | Write opcode ex |     |     |     |     |     |     |     |

- Bit\[0-31\]: opcode
  - Read opcode (instruction)
  - Read opcode extension byte for Octal DDR
  - Write opcode (instruction)
  - Write opcode extension byte for Octal DDR

### QFC_XIP_WIDTH

- Description: QFC XIP Mode of transfer width Register
- Address Offset: 0x0018
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  |  21   | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     | width |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0-5\]: Mode of transfer width
- Bit \[1:0\]: SPI lane mode for instruction
  - 00 - Single Lane mode
  - 01 - Dual Lane mode
  - 10 - Quad Lane mode
  - 11 - Octal Lane mode
- Bit \[3:2\]: SPI lane mode for address bytes
  - 00 - Single Lane mode
  - 01 - Dual Lane mode
  - 10 - Quad Lane mode
  - 11 - Octal Lane mode
- Bit \[5:4\]: SPI lane mode for data bytes
  - 00 - Single Lane mode
  - 01 - Dual Lane mode
  - 10 - Quad Lane mode
  - 11 - Octal Lane mode

### QFC_XIP_SSEL

- Description: QFC XIP SPI Slave select configuration Register
- Address Offset: 0x001C
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  |  22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:----:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     | ssel |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0-6\]: SPI Slave select configuration

> Up to 16 slaves supported under master control.

### QFC_XIP_DUMCYCS

- Description: QFC XIP Read and write dummy cycles configuration Register
- Address Offset: 0x0020
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| Read dummy cycles |  |  |  |  |  |  |  | Write dummy cycles |  |  |  |  |  |  |  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[15-0\]: dummy cycles
- Bit\[7-0\]: Write Dummy cycles configuration
- Bit\[15-8\]: Read Dummy cycles configuration

### QFC_XIP_CFG

- Description: QFC XIP configure Register
- Address Offset: 0x0024
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  |    26    | 25  | 24  |    23     | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:--------:|:---:|:---:|:---------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     | CLK | LSB | SDB | DDR mode |     |     | PRESCALER |     |     |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

- Bit\[0-7\]: Prescaler value for Serial clock generation
- Bit\[8-10\]: DDR mode configuration
  - Bit \[8\]: DDR control for instruction
  - Bit \[9\]: DDR control for address
  - Bit \[10\]: DDR control for data
- Bit\[11\]: Side band configuration
  - 0- No sideband
  - 1-DQS
- Bit\[12\]: LSB drive first control
- Bit\[13\]: Clock Phase control

### QFC_CSR_CTRL

- Description: QFC CSR Control Register
- Address Offset: 0x0200
- Reset Value: 0x0000 0040

| 31  | 30  | 29  | 28  | 27  |  26  | 25  | 24  |  23  | 22  |  21   | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:----:|:---:|:---:|:----:|:---:|:-----:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     | HOLD | WP  | IO  | Mode |     |  ICG  |     |     |     |     |     |
| 15  | 14  | 13  | 12  | 11  |  10  |  9  |  8  |  7   |  6  |   5   |  4  |  3  |  2  |  1  |  0  |
| ICG |     |     |     |     |      |     |     |      |     | WIDTH |     | LSB | CLK | CLK | EN  |

| Fields | Width | Field Bits | RW | Reset Value | Description |
|---|---|---|---|---|---|
| CTRL_ENABLE | 1 | 0 | RW | 0x0 | Core enable<br>This bit controls the SPI Master core, <br>• When value is 1, SPI Master core is enabled to process. <br>• When value is 0, SPI Master core is disabled. |
| CTRL_CLK_POLARITY | 1 | 1 | RW | 0x0 | SPI Clock Polarity Bit <br>• 1= Active-low clocks selected. In idle state SCK is high. <br>• 0 = Active-high clocks selected. In idle state SCK is low. |
| CTRL_CLK_PHASE | 1 | 2 | RW | 0x0 | SPI Clock Phase Bit <br>• 1 = Sampling of data occurs at even edges (2,4,6,...,16) of the SCK clock <br>• 0 = Sampling of data occurs at odd edges (1,3,5,...,15) of the SCK clock |
| CTRL_LSB_FIRST | 1 | 3 | RW | 0x0 | Data is transferred least significant bit first. |
| CTRL_WIDTH | 2 | 5:4 | RW | 0x0 | SPI data width <br>• 2‟b00: Single lane mode <br>• 2‟b01: Dual lane mode <br>• 2‟b10: Quad lane mode <br>• 2‟b11: Octal lane mode |
| CTRL_ICG | 16 | 21:6 | RW | 0x1 | Inter command gap |
| CTRL_MODE | 2 | 23:22 | RW | 0x0 | Mode of operation of SPI controller <br>• 2‟b00 – Motorola <br>• 2‟b01 - TI <br>• 2‟b10 - National <br>• 2‟b11 - Reserved |
| CTRL_IO_MODE | 1 | 24 | RW | 0x0 | Mode of operation of IO pins |
| CTRL_WP | 1 | 25 | RW | 0x0 | This bit is used for write protect. Write protect will drive on spiout2 signal while in single or dual mode |
| CTRL_HOLD | 1 | 26 | RW | 0x0 | This bit is used for hold in standard mode to drive the spiout3 signal while in single or dual mode. |

### QFC_CSR_CMD_CTRL

- Description: QFC CSR controls the command processing Register
- Address Offset: 0x0200
- Reset Value: 0x0000 0100

|      31       | 30  | 29  | 28  | 27  | 26  | 25  | 24  |     23      | 22  | 21  |    20     | 19  | 18  | 17  | 16  |
|:-------------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:-----------:|:---:|:---:|:---------:|:---:|:---:|:---:|:---:|
|               |     |     |     |     |     |     |     |             |     |  A  | CMD_COUNT |     |     |     |     |
|      15       | 14  | 13  | 12  | 11  | 10  |  9  |  8  |      7      |  6  |  5  |     4     |  3  |  2  |  1  |  0  |
| CMD_PRESCALER |     |     |     |     |     |     |     | CMD_SLV_SEL |     |     |           |     |     |     |  P  |

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| CMD_PENDING | 1 | 0 | RW | 0x0 | Command processing is pending |
| CMD_SLV_SEL | 7 | 7:1 | RW | 0x0 | Command slave select |
| CMD_PRESCALER | 8 | 15:8 | RW | 0x1 | Prescaler for controller clock frequency |
| CMD_COUNT | 5 | 20:16 | RW | 0x0 | Number of commands in command FIFO |
| CMD_ABORT | 1 | 21 | RW | 0x0 | Abort current processing of commands in command FIFO |

### QFC_CSR_FIFO_FLUSH

- Description: QFC CSR flush FIFO Register
- Address Offset: 0x0214
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
|     |     |     |     |     |     |     |     |     |     |     |     |     | CMD | RX  | TX  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| TX_FIFO_FLUSH | 1 | 0 | W | 0x0 | When writing value as 1, TX FIFO gets flushed. Flush signal gets cleared by writing value to 0 |
| RX_FIFO_FLUSH | 1 | 1 | W | 0x0 | When writing value as 1, RX FIFO gets flushed. Flush signal gets cleared by writing value to 0 |
| CMD_FIFO_FLUSH | 1 | 1 | W | 0x0 | When writing value as 1, CMD FIFO gets flushed. Flush signal gets cleared by writing value to 0 |

### QFC_CSR_FIFO_THRESHOLD

- Description: QFC CSR Register holds the threshold value for Command FIFO, TX FIFO and RX FIFO
- Address Offset: 0x0218
- Reset Value: 0x0000 0000

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
|  |  |  |  |  |  |  |  | CMD_FIFO_THRESHOLD |  |  |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
| RX_FIFO_THRESHOLD |  |  |  |  |  |  |  | TX_FIFO_THRESHOLD |  |  |  |  |  |  |  |

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| TX_FIFO_THRESHOLD | 8 | 7:0 | W | 0x00 | This bit field holds the threshold value for Transmit FIFO. |
| RX_FIFO_THRESHOLD | 8 | 15:8 | W | 0x00 | This bit field holds the threshold value for Receive FIFO. |
| CMD_FIFO_THRESHOLD | 8 | 23:16 | W | 0x00 | This bit field hold the threshold value for Command FIFO |

### QFC_CSR_DATA_FIFO_STATUS

- Description: QFC CSR Register for transmit and receive FIFO status
- Address Offset: 0x021C
- Reset Value: 0xA820 2080

| 31 | 30 | 29 | 28 | 27 | 26 | 25 | 24 | 23 | 22 | 21 | 20 | 19 | 18 | 17 | 16 |
|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| TE | TF | RE | RF | RX_FIFO_AVAIL |  |  |  |  |  | TX_FIFO_AVAIL |  |  |  |  |  |
| 15 | 14 | 13 | 12 | 11 | 10 | 9 | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|  |  | RX_FIFO_DEPTH |  |  |  |  |  | TX_FIFO_DEPTH |  |  |  |  |  |  |  |

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| TX_FIFO_DEPTH | 8 | 7:0 | R | 0x80 | This field has the status of TX FIFO depth supported. |
| RX_FIFO_DEPTH | 6 | 13:8 | R | 0x20 | This field has the status of RX FIFO depth supported. |
| TX_FIFO_AVAIL | 8 | 21:14 | R | 0x80 | This field has the status of TX FIFO free space. |
| RX_FIFO_AVAIL | 6 | 27:22 | R | 0x20 | This field has the status of RX FIFO free space |
| RX_FIFO_FULL | 1 | 28 | R | 0x0 | This field indicates the RX FIFO full status. |
| RX_FIFO_EMPTY | 1 | 29 | R | 0x1 | This field indicates the RX FIFO empty status. |
| TX_FIFO_FULL | 1 | 30 | R | 0x0 | This field indicates the TX FIFO full status. |
| TX_FIFO_EMPTY | 1 | 31 | R | 0x1 | This field indicates the TX FIFO empty status. |

- Note:
  - Based on the TX and RX FIFO DEPTH the default reset value will change.
  - The default TX FIFO depth is 0x80, reset value for bit \[7:0\] is 0x80. If TX_FIFO_DEPTH parameter is overwritten, the reset value will vary based on the depth.
  - The default RX FIFO depth is 0x20, reset value for bit \[13:8\] is 0x20. If RX_FIFO_DEPTH parameter is overwritten, the reset value will vary based on the depth.

### QFC_CSR_CMD_FIFO_STATUS

- Description: QFC CSR Register for command status
- Address Offset: 0x0220
- Reset Value: 0x0000 2820

| 31  | 30  | 29  | 28  |       27       | 26  | 25  | 24  | 23  | 22  |       21       | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|:--------------:|:---:|:---:|:---:|:---:|:---:|
|     |     |  E  |  F  | CMD_FIFO_AVAIL |     |     |     |     |     | CMD_FIFO_DEPTH |     |     |     |     |     |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| CMD_FIFO_DEPTH | 6 | 5:0 | R | 0x20 | This field has the status of CMD FIFO depth supported. |
| CMD_FIFO_AVAIL | 6 | 11:6 | R | 0x20 | This field has the status of CMD FIFO free space. |
| CMD_FIFO_FULL | 1 | 12 | R | 0x00 | This field indicates the CMD FIFO full status. |
| CMD_FIFO_EMPTY | 1 | 13 | R | 0x01 | This field indicates the CMD FIFO empty status. |

- Note:
  - Based on the CMD_FIFO_DEPTH the default reset value gets change.
  - The default CMD FIFO depth is 6’h20, reset value for bit \[5:0\] is 0x20. If CMD_FIFO_DEPTH parameter is overwritten, the reset value will vary based on the depth.

### QFC_CSR_IRQ_ENABLE

- Description: QFC CSR Register used for Interrupt enable.

> This register controls the masking of interrupt. When the particular bit in this register is “0” then the corresponding Interrupt in the IRQ_STATUS register will be masked.

- Address Offset: 0x0224
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| CEM | CFU | COR | CUR | CTT | REM | RFU | ROR | RUR | RTT | TEM | TFU | TOR | TTU | TTT | DO  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| IRQ_CMD_DONE | 1 | 0 | RW | 0x0 | This bit enables the interrupt for SPI Master is done with command transmission. |
| IRQ_TX_FIFO_TT | 1 | 1 | RW | 0x0 | This bit enables the interrupt for TX FIFO count reaches its threshold value. |
| IRQ_TX_FIFO_UR | 1 | 2 | RW | 0x0 | This bit enables the interrupt for TX FIFO underrun. |
| IRQ_TX_FIFO_OR | 1 | 3 | RW | 0x0 | This bit enables the interrupt for TX FIFO overrun. |
| IRQ_TX_FIFO_FULL | 1 | 4 | RW | 0x0 | This bit enables the interrupt for TX FIFO full. |
| IRQ_TX_FIFO_EMPTY | 1 | 5 | RW | 0x0 | This bit enables the interrupt for TX FIFO empty. |
| IRQ_RX_FIFO_TT | 1 | 6 | RW | 0x0 | This bit enables the interrupt for RX FIFO count reaches its threshold value. |
| IRQ_RX_FIFO_UR | 1 | 7 | RW | 0x0 | This bit enables the interrupt for RX FIFO underrun. |
| IRQ_RX_FIFO_OR | 1 | 8 | RW | 0x0 | This bit enables the interrupt for RX FIFO overrun. |
| IRQ_RX_FIFO_FULL | 1 | 9 | RW | 0x0 | This bit enables the interrupt for RX FIFO full. |
| IRQ_RX_FIFO_EMPTY | 1 | 10 | RW | 0x0 | This bit enables the interrupt for RX FIFO empty. |
| IRQ_CMD_FIFO_TT | 1 | 11 | RW | 0x0 | This bit enables the interrupt for Command FIFO reaches its threshold value. |
| IRQ_CMD_FIFO_UR | 1 | 12 | RW | 0x0 | This bit enables the interrupt for Command FIFO underrun. |
| IRQ_CMD_FIFO_OR | 1 | 13 | RW | 0x0 | This bit enables the interrupt for Command FIFO overrun. |
| IRQ_CMD_FIFO_FULL | 1 | 14 | RW | 0x0 | This bit enables the interrupt for Command FIFO full. |
| IRQ_CMD_FIFO_EMPTY | 1 | 15 | RW | 0x0 | This bit enables the interrupt for Command FIFO empty. |

### QFC_CSR_IRQ_STATUS

- Description: QFC CSR Register holds the Controller interrupt status
- Address Offset: 0x0228
- Reset Value: 0x0000 0000

| 31  | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| CEM | CFU | COR | CUR | CTT | REM | RFU | ROR | RUR | RTT | TEM | TFU | TOR | TTU | TTT | DO  |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|

| Fields | Width | Field Bits | RW | Reset Value | Description |
|:---|:---|:---|:---|:---|:---|
| IRQ_CMD_DONE | 1 | 0 | R | 0x0 | Interrupt status bit to indicate that SPI Master has done command transaction. |
| IRQ_TX_FIFO_TT | 1 | 1 | R | 0x0 | Interrupt status bit to indicate that when TX FIFO count is less than configured TX FIFO threshold value. |
| IRQ_TX_FIFO_UR | 1 | 2 | R | 0x0 | Interrupt status bit to indicate the TX FIFO Underrun. |
| IRQ_TX_FIFO_OR | 1 | 3 | R | 0x0 | Interrupt status bit to indicate the TX FIFO Overrun. |
| IRQ_TX_FIFO_FULL | 1 | 4 | R | 0x0 | Interrupt status bit to indicate the TX FIFO gets full. |
| IRQ_TX_FIFO_EMPTY | 1 | 5 | R | 0x0 | Interrupt status bit to indicate the TX FIFO was empty. |
| IRQ_RX_FIFO_TT | 1 | 6 | R | 0x0 | Interrupt status bit to indicate when RX FIFO count is greater than RX FIFO threshold value. |
| IRQ_RX_FIFO_UR | 1 | 7 | R | 0x0 | Interrupt status bit to indicate the RX FIFO Underrun. |
| IRQ_RX_FIFO_OR | 1 | 8 | R | 0x0 | Interrupt status bit to indicate the RX FIFO overrun. |
| IRQ_RX_FIFO_FULL | 1 | 9 | R | 0x0 | Interrupt status bit to indicate RX FIFO gets full. |
| IRQ_RX_FIFO_EMPTY | 1 | 10 | R | 0x0 | Interrupt status bit to indicate RX FIFO was empty. |
| IRQ_CMD_FIFO_TT | 1 | 11 | R | 0x0 | Interrupt status bit to indicate when Command FIFO count is less than Command FIFO threshold value. |
| IRQ_CMD_FIFO_UR | 1 | 12 | R | 0x0 | Interrupt status bit to indicate the command FIFO Underrun |
| IRQ_CMD_FIFO_OR | 1 | 13 | R | 0x0 | Interrupt status bit to indicate the Command FIFO overrun. |
| IRQ_CMD_FIFO_FULL | 1 | 14 | R | 0x0 | Interrupt status bit to indicate the Command FIFO gets full. |
| IRQ_CMD_FIFO_EMPTY | 1 | 15 | R | 0x0 | Interrupt status bit to indicate the command FIFO was empty. |

- Note:
  - When reset is asserted, the reset value for IRQ_STATUS register will be 0x00.
  - Once reset is deasserted, the interrupt status of bit \[5\], \[10\], \[15\] will be set.
    - Bit \[5\] is interrupt bit for TX FIFO empty.
    - Bit \[10\] is interrupt bit for RX FIFO empty.
    - Bit \[15\] is interrupt bit for CMD FIFO empty.
- After the reset deassertion, the empty signal of FIFO was sampled and interrupt status bits are set.

### QFC_CSR_TX_FIFO

- Description: QFC CSR Register for the transmit FIFO
- Address Offset: 0x0234
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| TX_FIFO |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| TX_FIFO |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: Data is loaded into this register before being transmitted.

> Software needs to write this register to push the transmit data bytes into TX FIFO. For example, if ‘n’ bytes to be transmitted, then it has to be written ‘n’ times.

### QFC_CSR_RX_FIFO

- Description: QFC CSR Register for the Receive FIFO
- Address Offset: 0x0238
- Reset Value: 0x0000 0000

|   31    | 30  | 29  | 28  | 27  | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  | 18  | 17  | 16  |
|:-------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| RX_FIFO |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |
|   15    | 14  | 13  | 12  | 11  | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |  2  |  1  |  0  |
| RX_FIFO |     |     |     |     |     |     |     |     |     |     |     |     |     |     |     |

- Bit\[31-0\]: This register is used to pop out the received data from RX FIFO.

> Software needs to read this register to fetch the sampled read data from RX FIFO. This field can be read after master generated the command done interrupt. For example, if ‘n’ bytes to be read, then it has to be read ‘n’ times.

### QFC_CSR_CMD_FIFO

- Description: QFC CSR Register CMD FIFO.

> The Command Data is loaded into this register before being transmitted. Software needs to write this register to populate the data for Transmit command. For example, if n’ command needs to initiate, then it has to be written ‘n’ times.

- Address Offset: 0x023C
- Reset Value: 0x0000 0000

| 31  |  30   | 29  | 28  |   27   | 26  | 25  | 24  | 23  | 22  | 21  | 20  | 19  |    18     | 17  | 16  |
|:---:|:-----:|:---:|:---:|:------:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---------:|:---:|:---:|
|     |       |     |     |        |     |     |     |     |     |     |     |     | SIDE_BAND |     |     |
| 15  |  14   | 13  | 12  |   11   | 10  |  9  |  8  |  7  |  6  |  5  |  4  |  3  |     2     |  1  |  0  |
| DDR | WIDTH |     |     | LENGTH |     |     |     |     |     |     |     | END |  OPCODE   |     |     |

| Fields | Width | Field Bits | RW | Reset Value | Description |
|---|---|---|---|---|---|
| OPCODE | 3 | 2:0 | RW | 0x0 | SPI Command type<br>3‟d0 – WRITE<br>3‟d1 – READ<br>3‟d2 – WRITE_READ<br>3‟d3 – NOP<br>3‟d4 – PAUSE |
| CMD_END | 1 | 3 | RW | 0x0 | Deassert select after current command |
| LENGTH | 8 | 11:4 | RW | 0x0 | Length of command in bits |
| WIDTH | 3 | 14:12 | RW | 0x0 | SPI pins width for this command<br>3‟d0 – Single lane mode<br>3‟d1 – Dual lane mode<br>3‟d2 – Quad lane mode<br>3‟d3 – Octal lane mode<br>3‟d4 – default data width, fetched from CONTROL register |
| DDR | 1 | 15 | RW | 0x0 | Enable DDR mode for this command<br>1‟b0 – SDR Mode<br>1‟b1 – DDR Mode |
| SIDE_BAND | 3 | 18:16 | RW | 0x0 | Check the side band signals<br>3‟d0 - NO SIDE BAND<br>3‟d1 - DQS – Data store for read operation |
