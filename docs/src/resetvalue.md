# RESETVALUE

*ResetValue* captures the actual reset value present at a reset event. The reason this is necessary is because the reset value could either be that built into the silicon, or it could come from a “trimming value” that is programmed via ReRAM bits. This vector can be read back to confirm that the reset vector is, in fact, where we expected it to be.

*default_value* specifies what the value would be if the *trimming_reset* ReRAM bits are not enabled with *trimming_reset_ena*.

## Register Listing for RESETVALUE

| **Register** | **Address** |
|----|----|
| [RESETVALUE_PC](https://ci.betrusted.io/cramium-cpu/resetvalue.html#resetvalue-pc) | [0xe001a000](https://ci.betrusted.io/cramium-cpu/resetvalue.html#resetvalue-pc) |

### RESETVALUE_PC

*Address: 0xe001a000 + 0x0 = 0xe001a000*

Latched value for PC on reset

<img src="images/resetvalue-image-01-resetvalue-pc.png" alt="RESETVALUE_PC register layout" class="register-layout">
