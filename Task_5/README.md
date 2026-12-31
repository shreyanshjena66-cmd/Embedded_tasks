\# Task 5: 8-bit Ripple Carry Adder



\## Overview

Structural 8-bit ripple carry adder built by chaining eight 1-bit full adder modules.

The 1-bit full adder modules have been made in two parts. The first part sum is made of two xor gates which are used because the signal is 1 whenever an odd number of inputs between a, b, and c\_in are 1. The second part is c\_out, implemented as ab + c\_in(a⊕b) using 2 AND gates and 1 OR gate by reusing the (a⊕b) signal from sum. This keeps the full adder to 5 gates total, compared to the direct SOP form (ab + bc\_in + ac\_in), which requires 3 AND gates and a 3-input OR gate (or 2 two-input OR gates). However, the 2nd way can sometimes be beneficial since 

every product term gets computed in 1 gate delay in parallel, while in our case it must wait for the output from the first xor gate. However, that is not much of a problem because in a ripple carry adder c\_in that ripples through is the signal that arrives later from the previous stage.





\## Files

\- `full\_adder.v` — 1-bit structural full adder using built-in Verilog gate primitives

\- `rca\_8bit.v` — 8-bit ripple carry adder

\- `tb\_rca\_8bit.v` — Testbench verifying edge cases and random test vectors

\- `Screenshots/` — GTKWave waveform and terminal test output



\## How to Run

```bash

iverilog -o rca\_sim full\_adder.v rca\_8bit.v tb\_rca\_8bit.v

vvp rca\_sim

gtkwave wave.vcd

```

