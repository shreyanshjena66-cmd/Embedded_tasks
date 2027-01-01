\# Task 4: Variable-Speed DC Motor ESC Controller (SimulIDE)



\## Overview

A low-side MOSFET-based Electronic Speed Controller (ESC) driven by an \*\*Arduino Uno\*\* using PWM (`D9`), controlled via a potentiometer (`A0`), with \*\*software soft-start / soft-stop ramping\*\* to limit inrush current and mechanical shock.



\---



\## Circuit Architecture

\* \*\*Microcontroller:\*\* Arduino Uno (internally powered at 5V in SimulIDE)

\* \*\*Control Input:\*\* 1 kΩ Potentiometer between `5V` and `GND`, wiper connected to `A0`

\* \*\*Gate Drive:\*\* `D9 (\~PWM)` → `220 Ω` current-limiting resistor → MOSFET Gate, with a `10 kΩ` pull-down resistor to `GND`

\* \*\*Power Stage:\*\* N-channel MOSFET (Source to `GND`, Drain to Motor `−`)

\* \*\*Load:\*\* 12V DC Motor (`+` to `+12V` battery, `−` to MOSFET Drain)

\* \*\*Protection:\*\* Reverse-biased flyback diode in parallel with the motor (cathode/stripe to `+12V`, anode to MOSFET Drain) to suppress inductive voltage spikes

\* \*\*Grounding:\*\* Common ground tying Arduino `GND`, MOSFET Source, potentiometer bottom, pull-down resistor, and 12V battery `−` together



\---



\## Firmware Logic (`esc\_controller.ino`)

\* Reads the 10-bit ADC value on `A0` (`0–1023`) and maps it to a target PWM duty cycle (`0–255`).

\* Implements non-blocking ramping (`millis()`): `actualPWM` steps toward `targetPWM` gradually rather than jumping instantaneously.

\* Outputs real-time telemetry over UART (`9600` baud) in the format:

&#x20; `Target (%) | Actual (%) | PWM (0-255)`



\---



\## Simulation Results \& Screenshots

Screenshots are saved in `Task\_4/Screenshots/`:



| File | Description | Observed Serial Output |

| :--- | :--- | :--- |

| `01\_idle\_0pct.png` | Potentiometer at 0%, motor stopped | `0% \\| 0% \\| 0` |

| `02\_ramping\_soft\_stop\_start.png` | Rapid sweep showing smooth ramp-down (soft-stop) and ramp-up (soft-start) | `Target` leads `Actual` (e.g., `0% \\| 94% \\| 240`, `80% \\| 76% \\| 196`) |

| `03\_full\_speed\_99pct.png` | Potentiometer at max dial position, motor at full speed | `99% \\| 99% \\| 254` \*(1022/1023 ADC rounding in SimulIDE)\* |



\---



\## Battery Runtime Estimation

Assuming a \*\*3S LiPo battery (`11.1V` nominal / `12.6V` full, `2200 mAh`)\*\* and a typical \*\*12V DC motor\*\* under continuous load:



\* \*\*Usable Battery Capacity\*\* (keeping a 20% safety reserve to avoid over-discharge):

&#x20; $$C\_{\\text{usable}} = 2.2\\text{ Ah} \\times 0.80 = 1.76\\text{ Ah}$$

\* \*\*Estimated Runtime\*\* across typical current draws:



| Operating State | Assumed Motor Current ($I$) | Arduino + Logic Overhead | Total Current ($I\_{\\text{total}}$) | Estimated Runtime ($C\_{\\text{usable}} / I\_{\\text{total}}$) |

| :--- | :---: | :---: | :---: | :---: |

| \*\*Idle (0% PWM)\*\* | `0.00 A` | `0.05 A` | `0.05 A` | `\~35.2 hours` |

| \*\*No-Load / Light Cruise (\~50%)\*\* | `0.50 A` | `0.05 A` | `0.55 A` | `\~3.2 hours` (`192 min`) |

| \*\*Moderate Load (100% PWM)\*\* | `1.50 A` | `0.05 A` | `1.55 A` | `\~1.14 hours` (`68 min`) |

| \*\*Heavy Load / Near-Stall\*\* | `3.00 A` | `0.05 A` | `3.05 A` | `\~0.58 hours` (`35 min`) |



\---



\## Project Structure

```text

Task\_4/

├── esc\_circuit.sim1

├── esc\_controller/

│   ├── esc\_controller.ino

│   └── build/arduino.avr.uno/esc\_controller.ino.hex

├── Screenshots/

│   ├── 01\_idle\_0pct.png

│   ├── 02\_ramping\_soft\_stop\_start.png

│   └── 03\_full\_speed\_99pct.png

└── README.md
```
