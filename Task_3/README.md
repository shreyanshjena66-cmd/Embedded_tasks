# Task 3: Flight Controller and Communication Protocols

## 1. What a Flight Controller Does
A flight controller (FC) is the embedded brain of a multirotor drone. Unlike a fixed-wing aircraft that is naturally stable in some axes, a quadcopter is inherently unstable—if left uncorrected for even a fraction of a second, small asymmetries in motor thrust, battery sag, or wind gusts will flip it over. The flight controller solves this by running a tight, continuous feedback loop hundreds to thousands of times per second.

At a high level, the FC has three main jobs:
1. **Sense** what the drone is doing right now (orientation, angular velocity, acceleration, altitude, and position).
2. **Compare** that measured state against what the pilot (or autonomous mission planner) is asking for.
3. **Actuate** by computing motor speed commands and sending them to the Electronic Speed Controllers (ESCs) to keep the craft stable and responsive.

## 2. Inside the Flight Control Loop
A modern flight controller runs on a high-speed microcontroller (commonly an ARM Cortex-M4/M7 such as an STM32F4, F7, or H7). Every control cycle follows the same pipeline:

- **Sensor Acquisition:** An Inertial Measurement Unit (IMU)—typically containing a 3-axis gyroscope and a 3-axis accelerometer—reports raw angular rates and linear accelerations. Because spinning propellers inject heavy mechanical vibration, raw sensor data is noisy.
- **Filtering & State Estimation:** The FC applies digital low-pass and notch filters to strip out motor vibration. Because gyroscopes drift over time and accelerometers are noisy during motion, the FC fuses both signals using a **complementary filter** or **Extended Kalman Filter (EKF)** to produce a clean, accurate estimate of roll, pitch, and yaw. Optional sensors like a barometer (altitude), magnetometer (heading), and GPS (global position) are fused into this same estimator.
- **Setpoints from RC / GCS:** The radio receiver (RX) passes the pilot's stick inputs—mapped to desired roll, pitch, yaw rate, and throttle—to the FC. In autonomous modes, a Ground Control Station (GCS) or companion computer provides waypoints instead.
- **PID Control:** The error ($e = \text{setpoint} - \text{measured}$) feeds into independent **Proportional-Integral-Derivative (PID)** loops for roll, pitch, and yaw.
  - **P (Proportional)** reacts immediately to the current error.
  - **I (Integral)** accumulates past error to fight steady-state offsets like wind or an off-center battery.
  - **D (Derivative)** opposes rapid changes in error to damp out overshoot and oscillation.
- **Motor Mixing:** The mixer translates the four abstract demands (throttle, roll, pitch, yaw) into individual thrust commands for each motor. For example, in an X-quadcopter, pitching forward speeds up the two rear motors and slows down the two front motors while keeping total thrust constant.
- **ESC Output:** Finally, the FC outputs these four motor commands to the ESCs, which drive the brushless DC (BLDC) motors.

## 3. Communication Protocols in a Drone
A flight controller never works alone; it sits at the center of a web of buses connecting sensors, receivers, ESCs, and telemetry radios. Different links have very different needs—some require ultra-fast short-range data, while others need noise immunity over long cables.

### On-Board Sensor Protocols (Chip-to-Chip)
- **I2C (Inter-Integrated Circuit):** A simple two-wire synchronous bus (`SDA` for data, `SCL` for clock) that lets many devices share the same lines using unique addresses. It is commonly used for slower peripherals like barometers, magnetometers, and OLED displays where wiring simplicity matters more than raw speed.
- **SPI (Serial Peripheral Interface):** A faster, full-duplex synchronous bus using four wires (`MOSI`, `MISO`, `SCLK`, and one `CS` chip-select per device). Because it supports much higher clock rates than I2C with lower latency, modern flight controllers connect primary IMUs (gyro/accel) and onboard blackbox flash memory over SPI.

### Receiver, Telemetry, and Companion Computer Protocols
- **UART (Universal Asynchronous Receiver-Transmitter):** A two-wire (`TX`, `RX`), point-to-point asynchronous serial link that requires both ends to agree on a baud rate. It is the workhorse for connecting GPS modules, telemetry radios, VTX control (SmartAudio/Tramp), and companion computers.
- **SBUS / CRSF (Serial RC Protocols):** Older radio receivers sent one separate PWM wire per channel, creating heavy wiring clutter. Modern digital serial protocols like **SBUS** (inverted UART, 100 kbps) and **CRSF** (Crossfire, up to 420 kbps, bidirectional) pack all channels—plus telemetry and link quality in CRSF—onto just 1–2 wires with lower latency.
- **MAVLink:** Unlike SPI or UART (which define electrical wires and bits), MAVLink is a lightweight *software messaging protocol* typically carried over UART or Wi-Fi/radio links. It packages commands, attitude data, and GPS waypoints for communication between the flight controller, a Ground Control Station (like Mission Planner or QGroundControl), and companion computers.

### Flight Controller to ESC Protocols
- **PWM (Pulse-Width Modulation):** The legacy analog-timed standard using a 1000–2000 µs pulse repeated at ~50–400 Hz. It is simple and universally supported, though relatively slow.
- **DShot (Digital Shot):** The modern digital standard that replaces pulse timing with a 16-bit digital packet (11-bit throttle, 1-bit telemetry request, 4-bit CRC checksum). Because it is digital, it requires no ESC calibration, resists electrical noise, supports very fast loop updates (e.g., DShot300/600 at 300–600 kbps), and enables bidirectional RPM telemetry for dynamic vibration filtering.

### Multi-Node Bus
- **CAN (Controller Area Network):** A robust two-wire differential bus (`CAN_H`, `CAN_L`) widely used in larger industrial and autonomous drones (DroneCAN/UAVCAN). Differential signaling makes it strongly resistant to electromagnetic interference from high-current power lines, allowing multiple smart nodes (GPS, power modules, ESCs) to share one reliable bus.

## 4. Protocol Comparison Table

| Protocol | Wires (Signal) | Typical Speed | Direction | Typical Use in a Drone |
| :--- | :--- | :--- | :--- | :--- |
| **I2C** | 2 (`SDA`, `SCL`) | 100 kbps – 400 kbps (up to 1 Mbps) | Half-duplex (Bidirectional) | Barometer, magnetometer, low-speed sensors |
| **SPI** | 4 (`MOSI`, `MISO`, `SCLK`, `CS`) | 1 MHz – 20+ MHz | Full-duplex | Primary IMU (gyro/accel), blackbox flash |
| **UART** | 2 (`TX`, `RX`) | 9.6 kbps – 921.6 kbps+ | Full-duplex (Point-to-point) | GPS, telemetry radios, companion computers |
| **SBUS** | 1 (inverted serial) | 100 kbps | Unidirectional (RX → FC) | Digital RC receiver link (up to 16 ch) |
| **CRSF** | 2 (`TX`, `RX`) | 400 – 420 kbps | Full-duplex | Low-latency RC control + telemetry |
| **PWM** | 1 per motor/channel | 50 Hz – 400 Hz | Unidirectional | Legacy ESCs, servos |
| **DShot** | 1 per motor | 150 kbps – 1.2 Mbps (e.g. DShot600) | Half-duplex (with Bidir DShot) | Modern digital ESC motor commands + RPM |
| **CAN** | 2 differential (`CAN_H`, `CAN_L`) | 125 kbps – 1 Mbps | Half-duplex (Multi-master) | Smart ESCs, DroneCAN GPS, industrial UAVs |