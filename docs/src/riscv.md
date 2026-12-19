# RISC-V

## CPU Core

This is a RISCV32-IMAC-Zkn(e/d) (32-bit, RV32 instruction set with integer, multiply, atomic, compressed, and AES cryptography extensions) CPU. It is based on the [VexRiscv](https://github.com/SpinalHDL/VexRiscv#vexriscv-architecture) core, and provides the following bus interfaces:

64-bit AXI-4 instruction cache bus (read-only cached) with full access to all locations in memory.

Data bus crossbar

- 0x60000000-7FFFFFFF: 32-bit AXI-4 data cache bus (r/w cached)
- 0x40000000-5FFFFFFF: 32-bit AXI-lite peripheral bus (r/w uncached)
- 0xe0000000-efffffff: 32-bit internal bus (r/w uncached) local to RV32
- All other locations in memory are not accessible by RV32 LD/ST unit

  All busses run at ACLK speed.

  WFI signal is broken out to wfi_active.

  satp signals broken out for coreuser interpretation.

The core itself contains the following features:

- VexRiscv CPU (simple, in-order RV32-IMAC with pipelining).
- Static branch prediction
- 4k, 4-way D-cache
- 4k, 4-way I-cache
- MMU and 8-entry TLB
- AES scalar instruction extensions, compliant with revision 20230723 of the RISC-V ISA.
- Non-cached regions (used for I/O):
  - 0x40000000 - 5FFFFFFF
  - 0xA0000000 - FFFFFFFF
  - Any non-cached regions not routed through peripheral bus are internal to the core block.

## Interrupt Controller

This device has an EventManager-based interrupt system. Individual modules generate *events* which are wired into a central interrupt controller.

When an interrupt occurs, you should look the interrupt number up in the CPU- specific interrupt table and then call the relevant module.

### Assigned Interrupts

The following interrupts are assigned on this system:

| **Interrupt** | **Module** |
|----|----|
| 0 | [IRQARRAY0](https://ci.betrusted.io/cramium-cpu/irqarray0.html) |
| 1 | [IRQARRAY1](https://ci.betrusted.io/cramium-cpu/irqarray1.html) |
| 10 | [IRQARRAY10](https://ci.betrusted.io/cramium-cpu/irqarray10.html) |
| 11 | [IRQARRAY11](https://ci.betrusted.io/cramium-cpu/irqarray11.html) |
| 12 | [IRQARRAY12](https://ci.betrusted.io/cramium-cpu/irqarray12.html) |
| 13 | [IRQARRAY13](https://ci.betrusted.io/cramium-cpu/irqarray13.html) |
| 14 | [IRQARRAY14](https://ci.betrusted.io/cramium-cpu/irqarray14.html) |
| 15 | [IRQARRAY15](https://ci.betrusted.io/cramium-cpu/irqarray15.html) |
| 16 | [IRQARRAY16](https://ci.betrusted.io/cramium-cpu/irqarray16.html) |
| 17 | [IRQARRAY17](https://ci.betrusted.io/cramium-cpu/irqarray17.html) |
| 18 | [IRQARRAY18](https://ci.betrusted.io/cramium-cpu/irqarray18.html) |
| 19 | [IRQARRAY19](https://ci.betrusted.io/cramium-cpu/irqarray19.html) |
| 2 | [IRQARRAY2](https://ci.betrusted.io/cramium-cpu/irqarray2.html) |
| 3 | [IRQARRAY3](https://ci.betrusted.io/cramium-cpu/irqarray3.html) |
| 4 | [IRQARRAY4](https://ci.betrusted.io/cramium-cpu/irqarray4.html) |
| 5 | [IRQARRAY5](https://ci.betrusted.io/cramium-cpu/irqarray5.html) |
| 6 | [IRQARRAY6](https://ci.betrusted.io/cramium-cpu/irqarray6.html) |
| 7 | [IRQARRAY7](https://ci.betrusted.io/cramium-cpu/irqarray7.html) |
| 8 | [IRQARRAY8](https://ci.betrusted.io/cramium-cpu/irqarray8.html) |
| 9 | [IRQARRAY9](https://ci.betrusted.io/cramium-cpu/irqarray9.html) |
| 22 | [MAILBOX](https://ci.betrusted.io/cramium-cpu/mailbox.html) |
| 23 | [MB_CLIENT](https://ci.betrusted.io/cramium-cpu/mb_client.html) |
| 21 | [SUSRES](https://ci.betrusted.io/cramium-cpu/susres.html) |
| 20 | [TICKTIMER](https://ci.betrusted.io/cramium-cpu/ticktimer.html) |
| 30 | [TIMER0](https://ci.betrusted.io/cramium-cpu/timer0.html) |
