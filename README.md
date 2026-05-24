# HDL Assignments by Vivaan Shetty
NTU CE Year 1
Tools needed: Icarus Verilog 12 + GTKWave + Ubuntu WSL2

---

## How to run

```bash
iverilog -o sim <module>.v tb.v
vvp sim
gtkwave <module>.vcd
```

---

## Assignment 1: Traffic Light Controller
4-way intersection FSM with pedestrian crossing button. 6 states, Moore model. Used a `ped_latch` to hold button presses across phases and a safety all-red buffer between transitions.

## Assignment 2: Combination Lock
5-digit lock (code: 2-9-8-0-7). Wrong digit resets sequence, 5 total wrong attempts locks the system. Separate `tries` counter that only clears on `rst`.

## Assignment 3: 8-bit ALU
8 operations via 4-bit opcode. Zero and carry flags. Used a 9-bit internal register for overflow detection. Includes saturating add and absolute difference on top of the standard ops.

## Assignment 4: Hardware Reaction Timer
Measures clock cycles between stimulus and response. Tracks personal best across rounds using an `initial` block so `rst` doesn't wipe it. Handles false starts and timeouts as separate states.

---

## NOTE:
**VCD files and binaries excluded via .gitignore — compile locally to simulate.**