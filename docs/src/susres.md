# SUSRES

## Suspend/Resume Helper

This module is a utility module that assists with suspend and resume functions. It has the ability to ‘reach into’ the Ticktimer space to help coordinate a clean, monatomic shut down from a suspend/resume manager that exists in a different, isolated process space from the TickTimer.

It also contains a register which tracks the current resume state. The bootloader controls the kernel’s behavior by setting this bit prior to resuming operation.

## Register Listing for SUSRES

| **Register** | **Address** |
|----|----|
| [SUSRES_CONTROL](https://ci.betrusted.io/cramium-cpu/susres.html#susres-control) | [0xe0001000](https://ci.betrusted.io/cramium-cpu/susres.html#susres-control) |
| [SUSRES_RESUME_TIME1](https://ci.betrusted.io/cramium-cpu/susres.html#susres-resume-time1) | [0xe0001004](https://ci.betrusted.io/cramium-cpu/susres.html#susres-resume-time1) |
| [SUSRES_RESUME_TIME0](https://ci.betrusted.io/cramium-cpu/susres.html#susres-resume-time0) | [0xe0001008](https://ci.betrusted.io/cramium-cpu/susres.html#susres-resume-time0) |
| [SUSRES_TIME1](https://ci.betrusted.io/cramium-cpu/susres.html#susres-time1) | [0xe000100c](https://ci.betrusted.io/cramium-cpu/susres.html#susres-time1) |
| [SUSRES_TIME0](https://ci.betrusted.io/cramium-cpu/susres.html#susres-time0) | [0xe0001010](https://ci.betrusted.io/cramium-cpu/susres.html#susres-time0) |
| [SUSRES_STATUS](https://ci.betrusted.io/cramium-cpu/susres.html#susres-status) | [0xe0001014](https://ci.betrusted.io/cramium-cpu/susres.html#susres-status) |
| [SUSRES_STATE](https://ci.betrusted.io/cramium-cpu/susres.html#susres-state) | [0xe0001018](https://ci.betrusted.io/cramium-cpu/susres.html#susres-state) |
| [SUSRES_INTERRUPT](https://ci.betrusted.io/cramium-cpu/susres.html#susres-interrupt) | [0xe000101c](https://ci.betrusted.io/cramium-cpu/susres.html#susres-interrupt) |
| [SUSRES_EV_STATUS](https://ci.betrusted.io/cramium-cpu/susres.html#susres-ev-status) | [0xe0001020](https://ci.betrusted.io/cramium-cpu/susres.html#susres-ev-status) |
| [SUSRES_EV_PENDING](https://ci.betrusted.io/cramium-cpu/susres.html#susres-ev-pending) | [0xe0001024](https://ci.betrusted.io/cramium-cpu/susres.html#susres-ev-pending) |
| [SUSRES_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/susres.html#susres-ev-enable) | [0xe0001028](https://ci.betrusted.io/cramium-cpu/susres.html#susres-ev-enable) |

### SUSRES_CONTROL

- Address: 0xe0001000 + 0x0 = 0xe0001000

<img src="images/susres-image-01-susres-control.png" alt="SUSRES_CONTROL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | PAUSE | Write a 1 to this field to request a pause to counting, 0 for free-run. Count pauses on the next tick quanta. |
| [1] | LOAD | If paused, write a *1* to this bit to load a resume value to the timer. If not paused, this bit is ignored.<br>Writing a 1 to this bit triggers the function. |

### SUSRES_RESUME_TIME1

- Address: 0xe0001000 + 0x4 = 0xe0001004
- Bits 32-63 of *SUSRES_RESUME_TIME*. Elapsed time to load. Loaded upon writing *1* to the load bit in the control register. This will immediately affect the msleep extension.

<img src="images/susres-image-02-susres-resume-time1.png" alt="SUSRES_RESUME_TIME1 register layout" class="register-layout">

### SUSRES_RESUME_TIME0

- Address: 0xe0001000 + 0x8 = 0xe0001008
- Bits 0-31 of SUSRES_RESUME_TIME.

<img src="images/susres-image-03-susres-resume-time0.png" alt="SUSRES_RESUME_TIME0 register layout" class="register-layout">

### SUSRES_TIME1

- Address: 0xe0001000 + 0xc = 0xe000100c
- Bits 32-63 of *SUSRES_TIME*. Cycle-accurate mirror copy of time in systicks, from the TickTimer.

<img src="images/susres-image-04-susres-time1.png" alt="SUSRES_TIME1 register layout" class="register-layout">

### SUSRES_TIME0

- Address: 0xe0001000 + 0x10 = 0xe0001010
- Bits 0-31 of SUSRES_TIME

<img src="images/susres-image-05-susres-time0.png" alt="SUSRES_TIME0 register layout" class="register-layout">

### SUSRES_STATUS

- Address: 0xe0001000 + 0x14 = 0xe0001014

<img src="images/susres-image-06-susres-status.png" alt="SUSRES_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**                                      |
|-----------|----------|------------------------------------------------------|
| \[0\]     | PAUSED   | When set, indicates that the counter has been paused |

### SUSRES_STATE

- Address: 0xe0001000 + 0x18 = 0xe0001018

<img src="images/susres-image-07-susres-state.png" alt="SUSRES_STATE register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | RESUME | Used to transfer the resume state information from the loader to Xous. If set, indicates we are on the resume half of a suspend/resume. |
| \[1\] | WAS_FORCED | Used by the bootloader to indicate to the kernel if the current resume was from a forced suspend (e.g. a timeout happened and a server may be unclean. |

### SUSRES_INTERRUPT

- Address: 0xe0001000 + 0x1c = 0xe000101c

<img src="images/susres-image-08-susres-interrupt.png" alt="SUSRES_INTERRUPT register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | INTERRUPT | Writing this causes an interrupt to fire. Used by Xous to initiate suspend/resume from an interrupt context.<br>Writing a 1 to this bit triggers the function. |

### SUSRES_EV_STATUS

- Address: 0xe0001000 + 0x20 = 0xe0001020
- This register contains the current raw level of the soft_int event trigger. Writes to this register have no effect.

<img src="images/susres-image-09-susres-ev-status.png" alt="SUSRES_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**             |
|-----------|----------|-----------------------------|
| \[0\]     | SOFT_INT | Level of the soft_int event |

### SUSRES_EV_PENDING

- Address: 0xe0001000 + 0x24 = 0xe0001024
- When a soft_int event occurs, the corresponding bit will be set in this register. To clear the Event, set the corresponding bit in this register.

<img src="images/susres-image-10-susres-ev-pending.png" alt="SUSRES_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | SOFT_INT | 1 if a *soft_int* event occurred. This Event is triggered on a **falling** edge. |

### SUSRES_EV_ENABLE

- Address: 0xe0001000 + 0x28 = 0xe0001028
- This register enables the corresponding soft_int events. Write a 0 to this register to disable individual events.

<img src="images/susres-image-11-susres-ev-enable.png" alt="SUSRES_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description**                        |
|-----------|----------|----------------------------------------|
| \[0\]     | SOFT_INT | Write a 1 to enable the soft_int Event |
