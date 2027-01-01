# Task 1: Seat-Belt Warning System (Option B)

## Overview
A 3-state Moore Finite State Machine (FSM) designed in Verilog to model a car's seat-belt warning system. It monitors `ignition`, `belt_fastened`, and `vehicle_moving` alongside an internal timeout counter (`TIMEOUT = 5` clock cycles):
- Turning the ignition on with the belt unfastened turns on the warning LED (`LED_WARNING`).
- If the belt stays unfastened for 5 clock cycles—or if the vehicle starts moving—the buzzer turns on alongside the LED (`LED_AND_BUZZER`).
- Fastening the belt or turning off the ignition resets the system to `IDLE`.

Because this is a **Moore FSM**, the outputs (`warning_led`, `buzzer`) depend only on the current state.

## State Diagram
```mermaid
stateDiagram-v2
    [*] --> IDLE : reset / ignition=0
    IDLE : IDLE\n(LED=0, Buzzer=0)
    LED_WARNING : LED_WARNING\n(LED=1, Buzzer=0)
    LED_AND_BUZZER : LED_AND_BUZZER\n(LED=1, Buzzer=1)

    IDLE --> LED_WARNING : ignition=1 & !belt & !moving
    IDLE --> LED_AND_BUZZER : ignition=1 & !belt & moving
    LED_WARNING --> LED_WARNING : ignition=1 & !belt & !moving & timer<4
    LED_WARNING --> LED_AND_BUZZER : ignition=1 & !belt & (moving | timer==4)
    LED_WARNING --> IDLE : ignition=0 | belt=1
    LED_AND_BUZZER --> IDLE : ignition=0 | belt=1
```

## State Transition Table

| Current State | Condition (`ignition`, `belt_fastened`, `vehicle_moving`, `timer`) | Next State | `warning_led` | `buzzer` |
| :--- | :--- | :--- | :---: | :---: |
| **Any State** | `reset == 1` OR `ignition == 0` | `IDLE` | 0 | 0 |
| **IDLE** | `ignition == 1 && belt_fastened == 1` | `IDLE` | 0 | 0 |
| **IDLE** | `ignition == 1 && belt_fastened == 0 && vehicle_moving == 1` | `LED_AND_BUZZER` | 0 | 0 |
| **IDLE** | `ignition == 1 && belt_fastened == 0 && vehicle_moving == 0` | `LED_WARNING` | 0 | 0 |
| **LED_WARNING** | `ignition == 1 && belt_fastened == 1` | `IDLE` | 1 | 0 |
| **LED_WARNING** | `ignition == 1 && belt_fastened == 0 && (vehicle_moving == 1 \|\| timer == 4)` | `LED_AND_BUZZER` | 1 | 0 |
| **LED_WARNING** | `ignition == 1 && belt_fastened == 0 && vehicle_moving == 0 && timer < 4` | `LED_WARNING` | 1 | 0 |
| **LED_AND_BUZZER** | `ignition == 1 && belt_fastened == 1` | `IDLE` | 1 | 1 |
| **LED_AND_BUZZER** | `ignition == 1 && belt_fastened == 0` | `LED_AND_BUZZER` | 1 | 1 |

## Test Cases Verified
1. **Case 1:** Belt fastened before the 5-cycle timeout → returns to `IDLE`, buzzer never triggers.
2. **Case 2:** Belt never fastened → timer reaches 4, transitions to `LED_AND_BUZZER`.
3. **Case 3:** Vehicle starts moving with belt unfastened → immediately triggers `LED_AND_BUZZER`, then clears once the belt is fastened.
4. **Case 4:** Ignition turned off midway → resets immediately to `IDLE`.

## Files
- `seatbelt_fsm.v` — Parameterized 3-state Moore FSM (`TIMEOUT = 5`)
- `tb_seatbelt_fsm.v` — Testbench covering all four scenarios with a `test_case` tracker signal
- `Screenshots/` — Labelled GTKWave waveform and terminal `$monitor` output

## How to Run
```bash
iverilog -o seatbelt_sim seatbelt_fsm.v tb_seatbelt_fsm.v
vvp seatbelt_sim
gtkwave seatbelt_wave.vcd
```