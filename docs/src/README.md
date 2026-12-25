# The Baochip-1x Reference Manual

The Baochip-1x is a System on Chip (SoC) with enhanced open source and high-assurance features. Fabricated
in TSMC22ULL, it has a 350MHz Vexriscv RV32-IMAC CPU with Sv32 (virtual memory) support,
along with 2MiB of integrated SRAM and 4MiB of integrated RRAM. RRAM is non-volatile
memory analogous to FLASH.

![SoC block diagram](./images/soc-top-diagram.png)

## Developer Resources

Support can be obtained via the Baochip [Discord](https://discord.gg/YTCTZBTPNa). Pull requests are welcome to this repo for edits and improvements to documentation. See [RTL](ch00-00-rtl-overview.md) for where to find the source code for the chip.

[Xous](https://github.com/betrusted-io/xous-core) is the Baochip-supported BSP for the Baochip-1x. It is a pure-Rust message passing operating system featuring virtual memory.

A [C SDK for Baochip-1x](https://github.com/ArmstrongSubero/dabao-sdk) is also available. It provides headers, libraries, a build system, peripheral drivers, and examples for bare-metal development on the Dabao evaluation board.

The ["Daric SDK"](https://github.com/crossbar-inc/daric-sdk) may also be of interest. Daric is the sister chip of the Baochip-1x. It is the exact same silicon chip, but it has the ARM cores activated instead of the RISC-V ones.
Most of the drivers and concepts apply across the two chips. This SDK is C-based, on top of ThreadX.


## Register-Source Code Documentation

Automatically generated documentation that links registers to lines of source code can be found at the following links:

- [Peripherals](https://ci.betrusted.io/bao1x/)
- [CPU](https://ci.betrusted.io/bao1x-cpu/)

These are recommended as primary sources of documentation. The register documentation within this book are derived from this ground truth to meet the demand for a "conventional" databook-style document.

## Errata

Please refer to [BLEP](https://github.com/baochip/baochip-1x/tree/main/blep) for a log of errata.

## Ordering Information

![Part number decoder](./images/pn-decoder.png)

Reels come in either 250 or 2,500 pieces.

Revision table:

- -ES: A0 die, RDL1, custom firmware (engineering sample)
- -WA: A0 die, RDL1, fw release 1
- -WB: A1 die, RDL1, fw release 1
- -TA: A0 die, RDL2, fw release 2
- -WD: A1 die, RDL2, fw release 2 (production qualified release)

### Distribution Information

- [Mouser Dabao EVB](https://www.mouser.com/en/ProductDetail/Baochip/BAOCHIP-DABAO-V3?qs=KLj0QfLrw0FWIsUMbUUs%252Bg%3D%3D)

- [Digikey BAO1X2S4F-WD(2500)](https://www.digikey.com/en/products/detail/baochip/BAO1X2S4F-WD-2500/30820722)
- [Digikey BAO1X2S4F-WD(250)](https://www.digikey.com/en/products/detail/baochip/BAO1X2S4F-WD-250/30820713)
- [Digikey Dabao EVB](https://www.digikey.com/en/products/detail/baochip/BAOCHIP-DABAO-V3/30820745)
- WA version of chip on Digikey will be discontinued once sold out, as it is solely for early access to developers before production silicon is qualified.

### Copyright Information

This manual is shared under a Creative Commons BY-4.0 International license. Please attribute to "Baochip, Inc." and cite the URL https://baochip.github.io/baochip-1x/.