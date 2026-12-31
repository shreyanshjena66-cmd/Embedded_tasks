\# Task 5: 8-bit Ripple Carry Adder



\## Overview

Structural 8-bit ripple carry adder built by chaining eight 1-bit full adder modules.

The 1-bit full adder modules have been made in two parts. The first part sum is made of two xor gates which are used because the signal is 1 whenever an odd number of inputs between a, b, and c\_in are 1. The second part is c\_out, implemented as ab + c\_in(a⊕b) using 2 AND gates and 1 OR gate by reusing the (a⊕b) signal from sum. This keeps the full adder to 5 gates total, compared to the direct SOP form (ab + bc\_in + ac\_in), which requires 3 AND gates and a 3-input OR gate (or 2 two-input OR gates). However, the 2nd way can sometimes be beneficial since 

every product term gets computed in 1 gate delay in parallel, while in our case it must wait for the output from the first xor gate. However, that is not much of a problem because in a ripple carry adder c\_in that ripples through is the signal that arrives later from the previous stage.


## Critical Path (Carry Propagation Delay)
In an 8-bit ripple carry adder, each full adder must wait for the carry-out (`c_out`) from the previous stage before its own `sum` and `c_out` are valid. This worst-case delay chain—from `c_in` (or `a[0]`/`b[0]`) through all eight stages to `c_out`—is the **critical path**.

Using the 5-gate full adder implementation:
- `a[0]`/`b[0]` to the first carry-out takes **3 gate delays** (`XOR` → `AND` → `OR`), while `c_in` to `c_out` across each subsequent stage takes **2 gate delays** (`AND` → `OR`, since `a ⊕ b` is already computed in parallel).
- For $N = 8$ bits, the worst-case carry propagation delay scales linearly as $O(N)$—specifically $1 + 2N = 17$ gate delays from `a[0]`/`b[0]` to `c_out` (or $2N = 16$ gate delays from `c_in` to `c_out`).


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

