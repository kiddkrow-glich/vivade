# TP2: building with blocks, testbenches and text files

**Goal:** reuse a block inside another block (hierarchy), test automatically with a **testbench** that reads its inputs from a text file, and let VHDL do the maths with `numeric_std`.

## Files
| Part | Design | Testbench | Data file |
|---|---|---|---|
| 1 | `Half_ADD.vhd` | `Half_ADD_TB.vhd` | `input_file_half.txt` |
| 2 | `full_adder.vhd` (uses Half_ADD) | `full_adder_TB.vhd` | `input_file_full.txt` |
| 3 | `rca_4bit.vhd` (uses full_adder) | `rca_4bit_TB.vhd` → writes `ouput_file.txt` | `input_file_4bit.txt` |
| 4 | `add_4bit.vhd` | `add_4bit_TB.vhd` → writes `ouput_file_add.txt` | `input_file_4bit.txt` |
| 4 | `mult_2bit.vhd` | `mult_2bit_TB.vhd` → writes `ouput_file_mult.txt` | `input_file_mult.txt` |

The TP calls every data file `input_file.txt`. Here each part has its own name, so you can keep everything in one Vivado project (`Project_ADD`) without overwriting anything.
Add **all** the `.txt` files as **simulation sources**.

---

## Part 1: what is a testbench?
A testbench is a VHDL file that plays the role of the lab bench: it **has no ports**, contains the circuit, and drives its inputs. Look at `Half_ADD_TB.vhd`. It always has the same 4 steps:

1. **`component`**: declare the circuit to test (copy its entity and replace `entity` with `component`).
2. **`signal ..._TB`**: the wires connected to it.
3. **`DUT : half_add port map (A => A_TB, ...)`**: place the circuit (DUT = Device Under Test). `A => A_TB` means "pin A of the circuit is connected to my wire A_TB".
4. **`process`**: the stimulus. Here it reads the file:
   ```vhdl
   readline(Finput, current_read_line);           -- one line of the file
   read(current_read_line, current_read_field1);  -- 1st value
   A_TB <= current_read_field1;
   wait for 10 ns;                                -- give the circuit time to answer
   ```
   `wait for 10 ns;` is the only thing that makes time pass. `wait;` at the end stops the process forever.

The extra packages are needed for text files (the TP says "définir les packages nécessaires"):
```vhdl
use IEEE.STD_LOGIC_TEXTIO.ALL;   -- read/write STD_LOGIC values
library std;
use std.textio.all;              -- TEXT, line, readline, writeline
```
In a process, `variable` is a temporary box that changes **immediately** (unlike a signal). We use variables to hold what we just read.

**Run it:** set `Half_ADD_TB` as top, run the simulation. The **Tcl Console** prints:
```
A = 0 B = 0 S = 0 C = 0
A = 0 B = 1 S = 1 C = 0
A = 1 B = 0 S = 1 C = 0
A = 1 B = 1 S = 0 C = 1
```

## Part 2: full adder from 2 half adders (structural)
`full_adder.vhd` places 2 `Half_ADD` blocks and 1 OR gate, exactly like figure 3:
```vhdl
HA1 : Half_ADD port map (A => A,  B => B,   S => s1, C => c1);
HA2 : Half_ADD port map (A => s1, B => Cin, S => S,  C => c2);
Cout <= c1 or c2;
```
`s1, c1, c2` are **internal signals**: wires that exist only inside the box.
Run `full_adder_TB`. You should get the 8 lines of the truth table from TP1.

## Part 3: 4-bit adder (ripple carry)
Chain 4 full adders: the carry of each one goes into the next (figure 4).
* `generic (N : INTEGER := 4)` is a parameter: the same code works for 8 or 16 bits.
* `STD_LOGIC_VECTOR (N-1 downto 0)` is a bus of N wires.
* `for i in 0 to N-1 generate ... end generate;` copies the full adder N times. It is exactly the same as writing FA0, FA1, FA2, FA3 by hand with `A(0)`, `A(1)`...
* The result has **5 bits** (`N downto 0`) because 15 + 15 = 30 needs 5 bits. The last carry becomes `S(4)`.
* The TP sheet writes `S : in`. That is a typo: S is an output, `out`.

`rca_4bit_TB` reads two 4-bit numbers per line and **writes to a file** this time:
```vhdl
file Foutput : TEXT open WRITE_MODE is "ouput_file.txt";
...
writeline(Foutput, L_out);
```
Results (`ouput_file.txt`, in `Project_ADD.sim/sim_1/behav/xsim/`):
```
A = 0011 B = 1110 S = 10001     -- 3 + 14 = 17
A = 1101 B = 1100 S = 11001     -- 13 + 12 = 25
...
```
In the waveform, right-click A_TB, B_TB, S_TB > Radix > Unsigned Decimal to read the numbers directly.

## Part 4: let VHDL do the maths (numeric_std)
A `STD_LOGIC_VECTOR` is just a set of wires: VHDL does not know it is a number. `numeric_std` adds the type `unsigned` (a positive number) and the operators `+` and `*`:
```vhdl
use IEEE.NUMERIC_STD.ALL;
S <= std_logic_vector( unsigned('0' & A) + unsigned('0' & B) );
```
Read it from the inside out:
1. `'0' & A`: add a 0 in front, so we have 5 bits and the carry has room.
2. `unsigned(...)`: treat the wires as a number.
3. `+`: add.
4. `std_logic_vector(...)`: turn the number back into wires.

The multiplier is the same idea: `P <= std_logic_vector( unsigned(A) * unsigned(B) );`. 2 bits × 2 bits gives 4 bits automatically (max 3 × 3 = 9 = `1001`).

`add_4bit_TB` gives exactly the same results as `rca_4bit_TB`: one line of maths replaces 4 full adders. Open both in **Open Elaborated Design** to compare the schematics.

## What you learned
* `component` + `port map` = hierarchy (blocks inside blocks).
* A testbench has no ports. `wait for` makes time pass.
* `textio` reads and writes text files.
* `generate` copies a block N times. `generic` is a parameter.
* `numeric_std`: `unsigned(...)`, `+`, `*`, then convert back with `std_logic_vector(...)`.
