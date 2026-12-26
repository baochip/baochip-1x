# AGENTS.md

## Key directories

- `docs/src` contains the source for the chip databook in mdbook format
- `blep` contains errata for the Baochip-1x. The errata covers material with security consequences, especially for cryptographic applications. Read all the errata and consider their impact before proceeding with your task.
- `rtl` contains the source code for the chip. Most relevant code is in `rtl/modules`. The top file is in `rtl/asic_top/rtl/daric_top.sv`; which RTL is actually in the final chip are managed in `rtl/asic_top/include`
- Some items are not included in the source tree. Significantly: The Cortex-M7 CPU (which is not available in the chip anyways); the NIC-400 bus matrix, and derivatives related to it; the Corigine USB device controller; ARM IP blocks (MDMA, RTC and one of the timers iirc), and analog functions are abstract (such as PLL, ADC, etc.).
- Drop-in OSS replacements were prepared for the key missing blocks. See https://github.com/baochip/vex-sim/ for a containerized verilator simulation of various "views" of the chip, and https://github.com/baochip/bio-sim for focus on just the BIO subsystem. Both repos have a `netlist` branch where the RTL description can be swapped out for the compiled netlist version; this is useful for exploration of timing side channels, fault hardening, and physical verification.
- `rtl/scripts/headergen/rtl_to_svd.py` is the path to the script used to generate the SVD files that drive Xous integration. The script is known to be imperfect on some corner cases and could use improvement.
