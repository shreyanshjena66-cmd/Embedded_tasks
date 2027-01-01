# Task 2: AC–DC Buck Converter Design & Simulation (LTspice)

## Overview
Design and transient simulation of a 230 V AC (50 Hz) to 12 V DC, 1 A buck converter using a full-bridge rectifier, DC bus filter capacitor, and a high-voltage NMOS buck stage operating at 50 kHz in Continuous Conduction Mode (CCM).

## Circuit Parameters
| Parameter | Value |
|---|---|
| AC Input (`V1`) | 230 V RMS (325.27 V peak), 50 Hz |
| Rectifier Diodes (`D1`–`D4`) | Ideal diode model (`D`) |
| DC Bus Capacitor (`C1`) | 47 µF |
| Switching Device (`M1`) | `STW11NM80` (800 V, 350 mΩ N-channel MOSFET) |
| Gate Drive (`V2`) | `PULSE(0 10 0 10n 10n 0.75u 20u)` (50 kHz, $D \approx 0.0375$) |
| Freewheeling Diode (`D5`) | Ideal diode model (`D`) |
| Filter Inductor (`L1`) | 1 mH ($R_s = 1\text{ m}\Omega$) |
| Output Capacitor (`C2`) | 100 µF |
| Load Resistor (`R1`) | 12 Ω (1 A nominal at 12 V) |
| Simulation Directive | `.tran 0 100m 0 0.5u` |

## Key Design Equations
- **Peak Rectified DC Voltage:** $V_{DC,\text{peak}} \approx 230\sqrt{2} \approx 325.27\text{ V}$
- **Duty Cycle (Buck, CCM):** $D = \frac{V_{\text{out}}}{V_{DC}} \approx \frac{12}{325} \approx 0.037$ ($t_{\text{on}} = 0.75\ \mu\text{s}$ at $T_s = 20\ \mu\text{s}$)
- **Inductor Current Ripple:** $\Delta I_L = \frac{(V_{DC} - V_{\text{out}}) D}{f_s L} \approx \frac{(325 - 12)(0.0375)}{50\times 10^3 \times 1\times 10^{-3}} \approx 0.235\text{ A}$

## Simulation Results (Steady State, 99.90 ms – 100.00 ms)
| Metric | Simulated Value | Notes |
|---|---|---|
| Output Voltage ($V_{\text{OUT}}$) | ~11.57 V – 11.58 V | Slight drop from 12 V due to MOSFET $R_{DS(\text{on})}$, diode drops, and 100 Hz bus ripple |
| Output Switching Ripple ($\Delta V_o$) | ~5 mV – 10 mV p-p | Clean 50 kHz switching ripple |
| Inductor Current ($I(L1)$) | 0.84 A (min) – 1.08 A (max) | $\Delta I_L \approx 0.24\text{ A}$, average $\approx 0.96\text{ A}$ |
| Conduction Mode | **CCM** | $I(L1)$ remains well above 0 A throughout steady state |

## Screenshots
- **Schematic:** `Screenshots/schematic.png`
- **DC Bus Voltage (`V_DC`):** `Screenshots/v_dc.png`
- **Output Voltage (`V_OUT`):** `Screenshots/v_out.png`
- **Output Voltage Ripple (Zoomed):** `Screenshots/v_out_ripple.png`
- **Inductor Current (Full):** `Screenshots/inductor_current_full.png`
- **Inductor Current (Zoomed, CCM):** `Screenshots/inductor_current.png`