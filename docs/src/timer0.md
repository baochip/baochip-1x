# TIMER0

## Timer

Provides a generic Timer core.

The Timer is implemented as a countdown timer that can be used in various modes:

- Polling : Returns current countdown value to software
- One-Shot: Loads itself and stops when value reaches 0
- Periodic: (Re-)Loads itself when value reaches 0

en register allows the user to enable/disable the Timer. When the Timer is enabled, it is automatically loaded with the value of *load* register.

When the Timer reaches 0, it is automatically reloaded with value of *reload* register.

The user can latch the current countdown value by writing to update_value register, it will update value register with current countdown value.

To use the Timer in One-Shot mode, the user needs to:

- Disable the timer
- Set the load register to the expected duration
- (Re-)Enable the Timer

To use the Timer in Periodic mode, the user needs to:

- Disable the Timer
- Set the load register to 0
- Set the reload register to the expected period
- Enable the Timer

For both modes, the CPU can be advertised by an IRQ that the duration/period has elapsed. (The CPU can also do software polling with update_value and value to know the elapsed duration)

## Register Listing for TIMER0

| **Register** | **Address** |
|----|----|
| [TIMER0_LOAD](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-load) | [0xe001c000](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-load) |
| [TIMER0_RELOAD](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-reload) | [0xe001c004](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-reload) |
| [TIMER0_EN](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-en) | [0xe001c008](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-en) |
| [TIMER0_UPDATE_VALUE](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-update-value) | [0xe001c00c](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-update-value) |
| [TIMER0_VALUE](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-value) | [0xe001c010](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-value) |
| [TIMER0_EV_STATUS](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-ev-status) | [0xe001c014](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-ev-status) |
| [TIMER0_EV_PENDING](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-ev-pending) | [0xe001c018](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-ev-pending) |
| [TIMER0_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-ev-enable) | [0xe001c01c](https://ci.betrusted.io/cramium-cpu/timer0.html#timer0-ev-enable) |

### TIMER0_LOAD

- Address: 0xe001c000 + 0x0 = 0xe001c000
- Load value when Timer is (re-)enabled. In One-Shot mode, the value written to this register specifies the Timer’s duration in clock cycles.

<img src="images/timer0-image-01-timer0-load.png" alt="TIMER0_LOAD register layout" class="register-layout">

### TIMER0_RELOAD

- Address: 0xe001c000 + 0x4 = 0xe001c004
- Reload value when Timer reaches 0. In Periodic mode, the value written to this register specify the Timer’s period in clock cycles.

<img src="images/timer0-image-02-timer0-reload.png" alt="TIMER0_RELOAD register layout" class="register-layout">

### TIMER0_EN

- Address: 0xe001c000 + 0x8 = 0xe001c008
- Enable flag of the Timer. Set this flag to 1 to enable/start the Timer. Set to 0 to disable the Timer.

<img src="images/timer0-image-03-timer0-en.png" alt="TIMER0_EN register layout" class="register-layout">

### TIMER0_UPDATE_VALUE

- Address: 0xe001c000 + 0xc = 0xe001c00c
- Update trigger for the current countdown value. A write to this register latches the current countdown value to value register.

<img src="images/timer0-image-04-timer0-update-value.png" alt="TIMER0_UPDATE_VALUE register layout" class="register-layout">

### TIMER0_VALUE

- Address: 0xe001c000 + 0x10 = 0xe001c010
- Latched countdown value. This value is updated by writing to update_value.

<img src="images/timer0-image-05-timer0-value.png" alt="TIMER0_VALUE register layout" class="register-layout">

### TIMER0_EV_STATUS

- Address: 0xe001c000 + 0x14 = 0xe001c014
- This register contains the current raw level of the zero event trigger. Writes to this register have no effect.

<img src="images/timer0-image-06-timer0-ev-status.png" alt="TIMER0_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**         |
|-----------|----------|-------------------------|
| \[0\]     | ZERO     | Level of the zero event |

### TIMER0_EV_PENDING

- Address: 0xe001c000 + 0x18 = 0xe001c018
- When a zero event occurs, the corresponding bit will be set in this register. To clear the Event, set the corresponding bit in this register.

<img src="images/timer0-image-07-timer0-ev-pending.png" alt="TIMER0_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | ZERO | *1* if a zero event occurred. This Event is triggered on a **falling** edge. |

### TIMER0_EV_ENABLE

- Address: 0xe001c000 + 0x1c = 0xe001c01c
- This register enables the corresponding zero events. Write a 0 to this register to disable individual events.

<img src="images/timer0-image-08-timer0-ev-enable.png" alt="TIMER0_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description**                    |
|-----------|----------|------------------------------------|
| \[0\]     | ZERO     | Write a 1 to enable the zero Event |
