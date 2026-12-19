# D11CTIME

## Deterministic Timeout

This module creates a heartbeat that is deterministic. If used correctly, it can help reduce timing side channels on secure processes by giving them an independent, coarse source of time. The idea is that a secure process may handle a request, and then wait for a heartbeat from the D11cTime module to change polarity, which occurs at a regular interval, before returning the result.

There is a trade-off on how frequent the heartbeat is versus information leakage versus overall throughput of the secure module’s responses. If the heartbeat is faster than the maximum time to complete a computation, then information leakage will occur; if it is much slower than the maximum time to complete a computation, then performance is reduced. Deterministic timeout is not the end-all solution; adding noise and computational confounders are also countermeasures to be considered, but this is one of the simpler approaches, and it is relatively hardware-efficient.

This block has been configured to default to 1.0ms period, assuming ACLK is 800.0MHz.

## Register Listing for D11CTIME

| **Register** | **Address** |
|----|----|
| [D11CTIME_CONTROL](https://ci.betrusted.io/cramium-cpu/d11ctime.html#d11ctime-control) | [0xe0000000](https://ci.betrusted.io/cramium-cpu/d11ctime.html#d11ctime-control) |
| [D11CTIME_HEARTBEAT](https://ci.betrusted.io/cramium-cpu/d11ctime.html#d11ctime-heartbeat) | [0xe0000004](https://ci.betrusted.io/cramium-cpu/d11ctime.html#d11ctime-heartbeat) |

### D11CTIME_CONTROL

- Address: 0xe0000000 + 0x0 = 0xe0000000

<img src="images/d11ctime-image-01-d11ctime-control.png" alt="D11CTIME_CONTROL register layout" class="register-layout">

| **Field** | **Name** | **Description**                                   |
|-----------|----------|---------------------------------------------------|
| \[31:0\]  | COUNT    | Number of ACLK ticks before creating a heart beat |

### D11CTIME_HEARTBEAT

- Address: 0xe0000000 + 0x4 = 0xe0000004

<img src="images/d11ctime-image-02-d11ctime-heartbeat.png" alt="D11CTIME_HEARTBEAT register layout" class="register-layout">

| **Field** | **Name** | **Description** |
|----|----|----|
| \[0\] | BEAT | Set to 1* *at the next *count* interval rollover since *clear* was set. |
