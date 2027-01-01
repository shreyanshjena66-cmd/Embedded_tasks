# ARK Embedded Subsystem Selection Tasks

Repository containing my submissions for the **Aerial Robotics Kharagpur (ARK) Embedded Selection Task**.

## Task Overview

| Task | Title | Tools / Stack | Directory |
| :--- | :--- | :--- | :--- |
| **Task 1** | Verilog FSM Design (Option B: Seat-Belt Warning System) | Icarus Verilog, GTKWave | [`Task_1/`](./Task_1/) |
| **Task 2** | AC-to-DC Buck Converter | LTspice | [`Task_2/`](./Task_2/) |
| **Task 3** | Reading Task: Flight Controller and Protocols | Written Report | [`Task_3/`](./Task_3/) |
| **Task 4** | Embedded C Task (Option A: Variable-Speed DC Motor ESC Controller) | Arduino IDE, SimulIDE | [`Task_4/`](./Task_4/) |
| **Task 5** | Basic 8-bit Adder in Verilog (Ripple Carry Adder) | Icarus Verilog, GTKWave | [`Task_5/`](./Task_5/) |

---

## Task Summaries

### Task 1: Verilog FSM Design (Seat-Belt Warning System)
Designed a finite state machine (FSM) in Verilog to monitor ignition, seat-belt status, and vehicle movement, driving warning LED and buzzer outputs across states (`IDLE`, `LED_WARNING`, `LED_AND_BUZZER`). Verified with a testbench and GTKWave waveforms.

### Task 2: AC-to-DC Buck Converter (LTspice)
Designed and simulated a `230 V AC (50 Hz)` to `12 V DC`, `1 A` buck converter operating at `50 kHz`:
- **Rectifier Stage:** Full-bridge rectifier with a `47 µF` smoothing capacitor.
- **Buck Stage:** `STW11NM80` MOSFET, `1 mH` inductor, and `100 µF` output capacitor.
- **Results:** Steady-state output settled around `~11.57 V – 11.58 V` with minimal ripple, operating in Continuous Conduction Mode (CCM).

### Task 3: Flight Controller and Protocols (Reading Task)
Written summary covering how a quadcopter flight controller operates and a comparison table of drone communication protocols (wires, speed, direction, and typical use).

### Task 4: Variable-Speed DC Motor ESC Controller (SimulIDE)
Built a low-side MOSFET-based Electronic Speed Controller driven by an **Arduino Uno** (`D9` PWM, `A0` 1 kΩ potentiometer) with a `12 V` DC motor, flyback diode protection, and non-blocking `millis()`-based **soft-start / soft-stop ramping**.
- Real-time UART telemetry (`9600` baud): `Target (%) | Actual (%) | PWM (0-255)`.
- Battery selection and runtime analysis based on a **3S LiPo (`11.1 V` nominal, `2200 mAh`)** with a 20% safety reserve.

### Task 5: 8-bit Ripple Carry Adder (Verilog)
Implemented a structural 8-bit ripple carry adder by chaining eight 5-gate 1-bit full adders (`full_adder.v` → `rca_8bit.v`). Includes testbench verification (`tb_rca_8bit.v`), GTKWave waveforms, and critical path analysis ($O(N)$ carry propagation delay).

---

## Repository Structure

```text
Embedded_tasks/
├── .gitignore
├── README.md
├── Task_1/                 # Verilog FSM Design (Seat-Belt Warning System)
│   ├── seatbelt_fsm.v
│   ├── tb_seatbelt_fsm.v
│   ├── README.md
│   └── Screenshots/
├── Task_2/                 # AC-to-DC Buck Converter (LTspice)
│   ├── buck_converter.asc
│   ├── README.md
│   └── Screenshots/
├── Task_3/                 # Flight Controller & Protocols (Reading Task)
│   └── README.md
├── Task_4/                 # Variable-Speed DC Motor ESC Controller (SimulIDE)
│   ├── esc_circuit.sim1
│   ├── esc_controller/
│   │   ├── esc_controller.ino
│   │   └── build/arduino.avr.uno/esc_controller.ino.hex
│   ├── README.md
│   └── Screenshots/
│       ├── 01_idle_0pct.png
│       ├── 02_ramping_soft_stop_start.png
│       └── 03_full_speed_99pct.png
└── Task_5/                 # 8-bit Ripple Carry Adder (Structural Verilog)
    ├── full_adder.v
    ├── rca_8bit.v
    ├── tb_rca_8bit.v
    ├── README.md
    └── Screenshots/
```