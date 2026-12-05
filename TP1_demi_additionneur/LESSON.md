# TP1: first steps in Vivado, half adder and full adder

**Goal:** create a project, write your first VHDL, simulate it by hand, and look at the schematic.
Read [Part 1 of the README](../README.md) first (10 min).

## Files
| File | What it is |
|---|---|
| `Half_ADD.vhd` | half adder: S = A xor B, R = A and B |
| `Full_ADD.vhd` | full adder written with its equations |

## 1. The half adder: understand every line
Open `Half_ADD.vhd`. It has 3 parts:
1. `library` / `use`: "I want the STD_LOGIC type". Copy these 2 lines into every file.
2. `entity`: the box seen from outside. 2 inputs (A, B), 2 outputs (S, R).
3. `architecture`: what happens inside:
   ```vhdl
   S <= A xor B;
   R <= A and B;
   ```
   Check it against the truth table: 1+1 = "10" in binary, so S = 0 and R (the carry) = 1.

## 2. In Vivado (TP steps 1 to 13)
1. New project, part `xc7a35tcpg236-1`, language VHDL (see README Part 2).
2. **Add Sources > Add or create design sources > Create File** `Half_ADD`, type VHDL.
   Paste the code from `Half_ADD.vhd`.
3. **Run Simulation > Run Behavioral Simulation**. No testbench yet, so you drive the inputs by hand:
   * Objects window: right-click **A** > **Force Constant** > 0. Same for **B** = 0.
   * Set the run time to **1000 ns** and click **Run for**.
   * Change the forced values (0 1, 1 0, 1 1) and run again each time. Check S and R against the table.
4. **RTL ANALYSIS > Open Elaborated Design**: you should see one XOR gate and one AND gate. That is what your 2 lines mean in hardware.

## 3. The full adder
A full adder also adds the **carry coming from the previous column** (Cin), like when you add by hand.
```
S    = A xor B xor Cin
Cout = (A and B) or (Cin and (A xor B))
```
Add `Full_ADD.vhd` as a new design source, right-click it > **Set as Top**, then simulate it the same way (force A, B, Cin). Check the 8 lines of the table:

| A B Cin | S Cout |
|---|---|
| 0 0 0 | 0 0 |
| 0 1 0 | 1 0 |
| 1 0 0 | 1 0 |
| 1 1 0 | 0 1 |
| 0 0 1 | 1 0 |
| 0 1 1 | 0 1 |
| 1 0 1 | 0 1 |
| 1 1 1 | 1 1 |

## What you learned
* `entity` = pins, `architecture` = behaviour.
* `<=` connects an output to logic. `and`, `or`, `xor`, `not` are the gates.
* Force Constant lets you test without writing a testbench. In TP2 you will automate this with a testbench.
