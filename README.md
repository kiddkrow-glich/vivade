# vivade: the 6 Vivado / VHDL lab projects (TP1 to TP6)

Every `.vhd` file here was compiled and simulated with Vivado 2018.2 (the version installed on this PC), and the expected results were checked.
The FPGA designs (TP4, TP5, TP6) were also synthesized, implemented and turned into bitstreams for the Basys 3 board (`xc7a35tcpg236-1`).

| Folder | What you build | New VHDL ideas |
|---|---|---|
| [TP1_demi_additionneur](TP1_demi_additionneur/LESSON.md) | half adder, full adder | `entity`, `architecture`, `<=`, `and/or/xor` |
| [TP2_additionneur_multiplieur](TP2_additionneur_multiplieur/LESSON.md) | full adder from half adders, 4-bit adder, multiplier | `component`, `port map`, vectors, `generate`, testbench, text files, `numeric_std` |
| [TP3_registres_compteur](TP3_registres_compteur/LESSON.md) | D flip-flop, shift registers, 8x8 register, mod-8 counter | `process`, rising edge, asynchronous reset, JK |
| [TP4_decodeurs_FPGA](TP4_decodeurs_FPGA/LESSON.md) | decoders 2→4 and 3→8, adder and multiplier **on the board** | `case`, slices, `.xdc` pins, bitstream, programming |
| [TP5_machines_etats](TP5_machines_etats/LESSON.md) | "101" detector: Mealy and Moore | `type` for states, the 3-part state machine |
| [TP6_LFSR](TP6_LFSR/LESSON.md) | flip-flops with sync/async reset, 8-bit LFSR | `generate` with flip-flops, `open`, clock constraints |

Do them **in order**. Each lesson only uses what the previous ones taught.

## Open a ready-made project in Vivado 2018.2
Each TP has a Vivado project already set up: open Vivado, **File > Project > Open...** (or double-click the `.xpr`):

| TP | Project file | Design top | Simulation top (what "Run Simulation" runs) |
|---|---|---|---|
| 1 | `TP1_demi_additionneur/TP1_project/TP1_project.xpr` | Half_ADD | Half_ADD (use Force Constant) |
| 2 | `TP2_additionneur_multiplieur/TP2_Project_ADD/TP2_Project_ADD.xpr` | rca_4bit | Half_ADD_TB |
| 3 | `TP3_registres_compteur/TP3_project/TP3_project.xpr` | Shift_reg_8x8 | TP3_simple_TB |
| 4 | `TP4_decodeurs_FPGA/TP4_dec_2x4/TP4_dec_2x4.xpr` | Dec_2x4 | dec_2x4_TB |
| 4 | `TP4_decodeurs_FPGA/TP4_dec_3x8/TP4_dec_3x8.xpr` | Dec_3x8 | dec_3x8_TB |
| 4 | `TP4_decodeurs_FPGA/TP4_add_4bit/TP4_add_4bit.xpr` | add_4bit | add_4bit |
| 4 | `TP4_decodeurs_FPGA/TP4_mult_2bit/TP4_mult_2bit.xpr` | mult_2bit | mult_2bit |
| 5 | `TP5_machines_etats/TP5_project/TP5_project.xpr` | DET_Mealy | DET_Mealy_TB |
| 6 | `TP6_LFSR/TP6_project/TP6_project.xpr` | LFSR | LFSR_TB (runs 3000 ns) |

* The projects are **linked** to the `.vhd`, `.txt` and `.xdc` files in the TP folder (they are not copies). Editing a file in Vivado edits the file in the folder.
* The text files are already added as simulation sources, so the testbenches find them without a full path.
* To run another testbench (for example `rca_4bit_TB` in TP2, `COUNT_8_TB` in TP3, `DFF_RS_TB` in TP6): **Sources > Simulation Sources > sim_1**, right-click it > **Set as Top**, then Run Simulation.
* TP5 Moore: Set as Top `DET_Moore` (Design Sources) and `DET_Moore_TB` (Simulation Sources).
* Keep the `vivade` folder together: if you move it, move the whole folder.

---

## Part 1: VHDL in 10 minutes (everything you need for the 6 TPs)

### 1. A VHDL file = one box
```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;     -- always these 2 lines: they give the type STD_LOGIC

entity MyBox is                  -- ENTITY = the OUTSIDE of the box (name + pins)
    Port ( A : in  STD_LOGIC;    -- in  = input
           B : in  STD_LOGIC;
           Y : out STD_LOGIC);   -- out = output   (no ";" after the last one)
end MyBox;

architecture Behavioral of MyBox is   -- ARCHITECTURE = the INSIDE (what it does)
begin
    Y <= A and B;                -- "<=" : connect Y to the result of A and B
end Behavioral;
```
* The file name should be the entity name: `MyBox.vhd`.
* VHDL does **not** care about upper/lower case: `half_add` = `Half_ADD`.
* `--` starts a comment.

### 2. Types
| Type | Meaning | Value written as |
|---|---|---|
| `STD_LOGIC` | one wire | `'0'`, `'1'` (single quotes). Also `'U'` = not initialized yet |
| `STD_LOGIC_VECTOR (3 downto 0)` | a bus of 4 wires, bit 3 on the left | `"1010"` (double quotes) |
| `A(2)` | one wire of the bus | |
| `A(1 downto 0)` | a slice (part) of the bus | |
| `'0' & A` | glue bits together (5 bits here) | |

### 3. Two worlds: concurrent and sequential
* **Outside a process** (directly after `begin`), all lines work **at the same time**, like real wires. Their order does not matter.
  ```vhdl
  S <= A xor B;
  C <= A and B;
  Y <= '1' when X = "11" else '0';        -- a condition, outside a process
  ```
* **Inside a `process`**, lines are read top to bottom, like a program. The process wakes up every time a signal in its **sensitivity list** `( ... )` changes.
  ```vhdl
  process (CLK)
  begin
      if CLK'event and CLK = '1' then     -- rising edge of the clock
          Q <= D;
      end if;
  end process;
  ```
  Inside a process you can use `if / elsif / else / end if;` and `case ... when ... end case;`.
* ⚠ Inside a process, a signal gets its new value only **at the end of the process**. That is why `R1 <= R0; R2 <= R1;` builds a shift register.

### 4. Building with blocks (structural)
```vhdl
architecture Structural of Big is
    component Small is                       -- 1) declare the block (copy of its entity)
        Port ( A, B : in STD_LOGIC; Y : out STD_LOGIC);
    end component;
    signal w : STD_LOGIC;                    -- 2) internal wire
begin
    U1 : Small port map (A => X1, B => X2, Y => w);   -- 3) place it: pin => wire
    U2 : Small port map (A => w,  B => X3, Y => Z);
end Structural;
```

### 5. Small rules that cause most errors
* You **cannot read an `out` port** inside the architecture. Use an internal `signal`, then copy it to the output at the end (`Q <= R;`).
* Every `if` needs its `end if;`, every `case` needs `when others =>` and `end case;`.
* In a testbench, give the clock a start value: `signal CLK_TB : STD_LOGIC := '0';`. Otherwise `not 'U'` stays `'U'` and the clock never moves.
* Numbers (`+`, `*`) need `use IEEE.NUMERIC_STD.ALL;` and the `unsigned(...)` conversion (see TP2 part 4).

---

## Part 2: the Vivado workflow (what you click)

### Create a project
1. **File > Project > New**, then **Next**.
2. Name and folder. Avoid spaces and accents in the path (e.g. `C:\vivado\TP1`).
3. **RTL Project** and tick **Do not specify sources at this time**.
4. Part: **xc7a35tcpg236-1** (the FPGA of the Basys 3). **Next > Finish**.
5. Flow Navigator > **Settings** > Target language = **VHDL**.

### Add a file
* **File > Add Sources** (or the **+** in the Sources window):
  * **Add or create design sources**: the circuits (`Half_ADD.vhd`, ...).
  * **Add or create simulation sources**: the testbenches (`..._TB.vhd`) **and** the `input...txt` files.
  * **Add or create constraints**: the `.xdc` pin files (TP4 to TP6).
* To use the files from this folder: **Add Files** and pick them, with **Copy sources into project** ticked.
* Or create an empty file (**Create File**), then paste the code.
* When creating a file, Vivado opens a "Define Module" window: just click **OK** (and **Yes**). The code you paste replaces it.

### Simulate
1. In **Sources > Simulation Sources**, right-click the testbench (or the design) > **Set as Top**.
2. **SIMULATION > Run Simulation > Run Behavioral Simulation**.
3. The waveform opens. Useful buttons: **zoom fit** (the magnifier with the square), **Restart** (|◀), **Run for** with a time (e.g. `1000 ns`).
4. For a bus, right-click > **Radix** > Binary / Unsigned Decimal / Hexadecimal.
5. Without a testbench (TP1): in the **Objects** window, right-click an input > **Force Constant** (value 0 or 1), then **Run for**.
6. `writeline(OUTPUT, ...)` messages appear in the **Tcl Console** at the bottom.

**Where are the text files?** A testbench opens files relative to the simulator folder:
`<project>/<project>.sim/sim_1/behav/xsim/`.
* The easy way: add `input_file.txt` as a **simulation source** and Vivado copies it there for you.
* If you get *"cannot open file"*, write the full path in the testbench using `/` and not `\`:
  `"C:/vivado/TP2/input_file_4bit.txt"`.
* The `output...txt` files written by the testbenches appear in that same `xsim` folder.

### See the circuit
* **RTL ANALYSIS > Open Elaborated Design** shows the schematic Vivado understood from your code.

### Put it on the Basys 3 board (TP4 to TP6)
1. Add the `.xdc` file as a constraint (or make it with **Open Elaborated Design > I/O Ports**: pick the Package Pin and choose **LVCMOS33** for I/O Std, then **Save** as `IO_Constraints.xdc`).
2. Check the **top** of Design Sources is the right entity (right-click > Set as Top).
3. **PROGRAM AND DEBUG > Generate Bitstream** (this runs Synthesis + Implementation first; it takes a few minutes).
4. Plug in the board by USB and switch it on. **Open Hardware Manager > Open Target > Auto Connect**.
5. Right-click **xc7a35t_0 > Program Device**, choose the `.bit` in `<project>.runs/impl_1/`, then **Program**.
6. Basys 3 pins used in these TPs:

| Board | Pin | | Board | Pin |
|---|---|---|---|---|
| SW0 | V17 | | LD0 | U16 |
| SW1 | V16 | | LD1 | E19 |
| SW2 | W16 | | LD2 | U19 |
| SW3 | W17 | | LD3 | V19 |
| SW4 | W15 | | LD4 | W18 |
| SW5 | V15 | | LD5 | U15 |
| SW6 | W14 | | LD6 | U14 |
| SW7 | W13 | | LD7 | V14 |
| BTNC (center) | U18 | | BTNU (up) | T18 |
| 100 MHz clock | W5 | | | |

⚠ Always **LVCMOS33**, and check the pins twice. A wrong pin setting can damage the board (the TP sheets warn about this too).
