# TICKTIMER

## TickTimer: A Practical Systick Timer

TIMER0 in the system gives a high-resolution, sysclk-speed timer which overflows very quickly and requires OS overhead to convert it into a practically usable time source which counts off in systicks, instead of sysclks.

The hardware parameter to the block is the divisor of sysclk, and sysclk. So if the divisor is 1000, then the increment for a tick is 1ms. If the divisor is 2000, the increment for a tick is 0.5ms.

Note to self: substantial area savings could be hand by being smarter about the synchronization between the always-on and the TickTimer domains. Right now about 1.8% of the chip is eaten up by ~1100 synchronization registers to cross the 64-bit values between the clock domains. Since the values move rarely, a slightly smarter method would be to create a lock-out around a read pulse and then create some false_path rules around the datapaths to keep the place/route from getting distracted by the cross-domain clocks.

## Configuration

This timer was configured with defaults of 64 bits, which rolls over in 584942417.36 years, with each bit giving 1.0ms resolution

## msleep Extension

The msleep extension is a Xous-specific add-on to aid the implementation of the msleep server.

msleep fires an interrupt when the requested time is less than or equal to the current elapsed time in systicks. The interrupt remains active until a new target is set, or masked.

There is a slight slip in time (~200ns) from when the msleep timer is set before it can take effect. This is because it takes many CPU clock cycles to transfer this data into the always-on clock domain, which runs at a much slower rate than the CPU clock.

## Register Listing for TICKTIMER

| **Register** | **Address** |
|----|----|
| [TICKTIMER_CONTROL](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-control) | [0xe001b000](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-control) |
| [TICKTIMER_TIME1](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-time1) | [0xe001b004](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-time1) |
| [TICKTIMER_TIME0](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-time0) | [0xe001b008](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-time0) |
| [TICKTIMER_MSLEEP_TARGET1](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-msleep-target1) | [0xe001b00c](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-msleep-target1) |
| [TICKTIMER_MSLEEP_TARGET0](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-msleep-target0) | [0xe001b010](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-msleep-target0) |
| [TICKTIMER_EV_STATUS](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-ev-status) | [0xe001b014](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-ev-status) |
| [TICKTIMER_EV_PENDING](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-ev-pending) | [0xe001b018](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-ev-pending) |
| [TICKTIMER_EV_ENABLE](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-ev-enable) | [0xe001b01c](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-ev-enable) |
| [TICKTIMER_CLOCKS_PER_TICK](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-clocks-per-tick) | [0xe001b020](https://ci.betrusted.io/cramium-cpu/ticktimer.html#ticktimer-clocks-per-tick) |

### TICKTIMER_CONTROL

*Address: 0xe001b000 + 0x0 = 0xe001b000*

<img src="images/ticktimer-image-01-ticktimer-control.png" alt="TICKTIMER_CONTROL register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|---|---|---|
| [0] | RESET | Write a *1* to this bit to reset the count to 0. This bit has priority over all other requests.<br>Writing a 1 to this bit triggers the function. |

### TICKTIMER_TIME1

*Address: 0xe001b000 + 0x4 = 0xe001b004*

Bits 32-63 of *TICKTIMER_TIME*. Elapsed time in systicks

<img src="images/ticktimer-image-02-ticktimer-time1.png" alt="TICKTIMER_TIME1 register layout" class="register-layout">

### TICKTIMER_TIME0

*Address: 0xe001b000 + 0x8 = 0xe001b008*

Bits 0-31 of *TICKTIMER_TIME*.

<img src="images/ticktimer-image-03-ticktimer-time0.png" alt="TICKTIMER_TIME0 register layout" class="register-layout">

### TICKTIMER_MSLEEP_TARGET1

*Address: 0xe001b000 + 0xc = 0xe001b00c*

Bits 32-63 of *TICKTIMER_MSLEEP_TARGET*. Target time in 1.0ms ticks

<img src="images/ticktimer-image-04-ticktimer-msleep-target1.png" alt="TICKTIMER_MSLEEP_TARGET1 register layout" class="register-layout">

### TICKTIMER_MSLEEP_TARGET0

*Address: 0xe001b000 + 0x10 = 0xe001b010*

Bits 0-31 of *TICKTIMER_MSLEEP_TARGET*.

<img src="images/ticktimer-image-05-ticktimer-msleep-target0.png" alt="TICKTIMER_MSLEEP_TARGET0 register layout" class="register-layout">

### TICKTIMER_EV_STATUS

*Address: 0xe001b000 + 0x14 = 0xe001b014*

This register contains the current raw level of the alarm event trigger. Writes to this register have no effect.

<img src="images/ticktimer-image-06-ticktimer-ev-status.png" alt="TICKTIMER_EV_STATUS register layout" class="register-layout">

| **Field** | **Name** | **Description**          |
|-----------|----------|--------------------------|
| \[0\]     | ALARM    | Level of the alarm event |

### TICKTIMER_EV_PENDING

*Address: 0xe001b000 + 0x18 = 0xe001b018*

When an alarm event occurs, the corresponding bit will be set in this register. To clear the Event, set the corresponding bit in this register.

<img src="images/ticktimer-image-07-ticktimer-ev-pending.png" alt="TICKTIMER_EV_PENDING register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | ALARM | *1* if a *alarm* event occurred. This Event is **level triggered** when the signal is **high**. |

### TICKTIMER_EV_ENABLE

*Address: 0xe001b000 + 0x1c = 0xe001b01c*

This register enables the corresponding alarm events. Write a 0 to this register to disable individual events.

<img src="images/ticktimer-image-08-ticktimer-ev-enable.png" alt="TICKTIMER_EV_ENABLE register layout" class="register-layout">

| **Field** | **Name** | **Description**                     |
|-----------|----------|-------------------------------------|
| \[0\]     | ALARM    | Write a 1 to enable the alarm Event |

### TICKTIMER_CLOCKS_PER_TICK

*Address: 0xe001b000 + 0x20 = 0xe001b020*

Clocks per tick, defaults to 800000

<img src="images/ticktimer-image-09-ticktimer-clocks-per-tick.png" alt="TICKTIMER_CLOCKS_PER_TICK register layout" class="register-layout">
