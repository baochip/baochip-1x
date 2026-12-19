# COREUSER

CoreUser is a hardware signal that indicates that the code executing is in a highly trusted piece of code. This is determined by examining a configurable combination of the SATP’s ASID, PPN values, and/or privilege bits from \$mstatus.mpp, allowing the OS to target certain virtual memory spaces as more trusted than others. CoreUser can only be computed when the RISC-V core is in Sv32 mode (that is, virtual memory has been enabled).

When specifying PPN values, two windows are provided, a and b. The windows are computed independently, and then OR’d together. The a and b windows should be non-overlapping. If they overlap, or the windows are poorly-specified, the behavior is not guaranteed. The intention of having two windows is not so that the OS can specify only two processes as CoreUser. Rather, the OS should design to allocate all CoreUser processes within a single range that is protected by a single window. The alternate window is provided only so that the OS can have a scratch space to re-organize or shuffle around process spaces at a higher level.

When specifying privilege, one specifies the state that must match for coreuser to be active. For a microkernel, one would specify a non-elevated permission level, as secure access is always delegated to a userland service. For a monokernel, one would specify an elevated permission level.

The CoreUser signal is not cycle-precise; it will assert roughly 2 cycles after the satp is updated. Furthermore, the satp ASID field is an advisory field that isn’t used by CPU hardware to enforce page access. You can think of coreuser as a signal that the kernel can control to indicate if the context we are swapping into should be trusted. Fortunately, any update to satp in a virtual memory OS should be followed by an sfence instruction (to invalidate TLB mappings etc.), which gives time for the coreuser signal to propagate through the pipeline.

Thus in practice by the time the first instruction of user code runs, coreuser should be set properly. However, from a security audit perspective, it is important to keep in mind that there is a race condition between the satp setting and user code execution.

## Register Listing for COREUSER

| **Register** | **Address** |
|----|----|
| [COREUSER_SET_ASID](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-set-asid) | [0xe0002000](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-set-asid) |
| [COREUSER_GET_ASID_ADDR](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-get-asid-addr) | [0xe0002004](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-get-asid-addr) |
| [COREUSER_GET_ASID_VALUE](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-get-asid-value) | [0xe0002008](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-get-asid-value) |
| [COREUSER_SET_PRIVILEGE](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-set-privilege) | [0xe000200c](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-set-privilege) |
| [COREUSER_CONTROL](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-control) | [0xe0002010](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-control) |
| [COREUSER_PROTECT](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-protect) | [0xe0002014](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-protect) |
| [COREUSER_WINDOW_AL](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-al) | [0xe0002018](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-al) |
| [COREUSER_WINDOW_AH](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-ah) | [0xe000201c](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-ah) |
| [COREUSER_WINDOW_BL](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-bl) | [0xe0002020](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-bl) |
| [COREUSER_WINDOW_BH](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-bh) | [0xe0002024](https://ci.betrusted.io/cramium-cpu/coreuser.html#coreuser-window-bh) |

### COREUSER_SET_ASID

- Address: 0xe0002000 + 0x0 = 0xe0002000

<img src="images/coreuser-image-01-coreuser-set-asid.png" alt="COREUSER_SET_ASID register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[8:0\] | ASID | ASID to set. Writing to this register commits the value in *trusted* to the specified *asid* value |
| \[9\] | TRUSTED | Set to *1* if the ASID is trusted |

### COREUSER_GET_ASID_ADDR

- Address: 0xe0002000 + 0x4 = 0xe0002004

<img src="images/coreuser-image-02-coreuser-get-asid-addr.png" alt="COREUSER_GET_ASID_ADDR register layout" class="register-layout">

| **Field** | **Name** | **Description**    |
|-----------|----------|--------------------|
| \[8:0\]   | ASID     | ASID to read back. |

### COREUSER_GET_ASID_VALUE

- Address: 0xe0002000 + 0x8 = 0xe0002008

<img src="images/coreuser-image-03-coreuser-get-asid-value.png" alt="COREUSER_GET_ASID_VALUE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | VALUE | Value corresponding to the ASID specified in *get_asid_addr*. *1* means trusted |

### COREUSER_SET_PRIVILEGE

- Address: 0xe0002000 + 0xc = 0xe000200c

<img src="images/coreuser-image-04-coreuser-set-privilege.png" alt="COREUSER_SET_PRIVILEGE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[1:0\] | MPP | Value of *mpp* bit from *mstatus* that must match for code to be trusted |

### COREUSER_CONTROL

- Address: 0xe0002000 + 0x10 = 0xe0002010

<img src="images/coreuser-image-05-coreuser-control.png" alt="COREUSER_CONTROL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | ENABLE | Enable *CoreUser* computation. When set to *1*, the settings are applied; when cleared to *0*, the *CoreUser* signal is always valid. Defaults to *0*. |
| \[1\] | ASID | When *1*, requires the ASID mapping to be trusted to assert *CoreUser* |
| \[2\] | PPN_A | When set to *1*, requires the *a* *ppn* window to be trusted to assert *CoreUser* |
| \[3\] | PPN_B | When set to *1*, requires the *b* *ppn* window to be trusted to assert *CoreUser* |
| \[4\] | PRIVILEGE | When set to *1*, requires the current privilege state to match that specified in *set_privilege.mpp* |

### COREUSER_PROTECT

- Address: 0xe0002000 + 0x14 = 0xe0002014
- Writing 1 to this bit prevents any further updates to CoreUser configuration status. Can only be reversed with a system reset.

<img src="images/coreuser-image-06-coreuser-protect.png" alt="COREUSER_PROTECT register layout" class="register-layout">

### COREUSER_WINDOW_AL

- Address: 0xe0002000 + 0x18 = 0xe0002018

<img src="images/coreuser-image-07-coreuser-window-al.png" alt="COREUSER_WINDOW_AL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[21:0\] | PPN | PPN match value, *a* window lower bound. Matches if ppn is greater than or equal to this value |

### COREUSER_WINDOW_AH

- Address: 0xe0002000 + 0x1c = 0xe000201c

<img src="images/coreuser-image-08-coreuser-window-ah.png" alt="COREUSER_WINDOW_AH register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[21:0\] | PPN | PPN match value, *a* window upper bound. Matches if ppn is less than or equal to this value (so a value of 255 would match everything from 0 to 255; resulting in 256 total locations |

### COREUSER_WINDOW_BL

- Address: 0xe0002000 + 0x20 = 0xe0002020

<img src="images/coreuser-image-09-coreuser-window-bl.png" alt="COREUSER_WINDOW_BL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[21:0\] | PPN | PPN match value, *b* window lower bound. Matches if ppn is greater than or equal to this value |

### COREUSER_WINDOW_BH

- Address: 0xe0002000 + 0x24 = 0xe0002024

<img src="images/coreuser-image-10-coreuser-window-bh.png" alt="COREUSER_WINDOW_BH register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[21:0\] | PPN | PPN match value, *b* window upper bound. Matches if ppn is less than or equal to this value (so a value of 255 would match everything from 0 to 255; resulting in 256 total locations |
