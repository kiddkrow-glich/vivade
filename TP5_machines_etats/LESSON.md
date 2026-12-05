# TP5: state machines, the "101" sequence detector (Mealy and Moore)

**Goal:** describe a **finite state machine** (FSM) in VHDL using the 3-part method from the course (chapter "Machines à états", slides "Ecriture VHDL").

## Files
| | Design | Testbench |
|---|---|---|
| Part 1 | `DET_Mealy.vhd` | `DET_Mealy_TB.vhd` |
| Part 2 | `DET_Moore.vhd` | `DET_Moore_TB.vhd` |
| Board | `IO_Constraints.xdc` (works for both) | |

---

## The idea
A bit arrives at each clock edge on `din`. We want `dout = 1` when the last 3 bits were `1 0 1`.
The machine "remembers where it is" in a **state**:
* A = nothing useful received
* B = just received `1`
* C = received `10`
* (Moore only) D = received `101`

## Step 1: invent a type for the states
```vhdl
type Etat is (A, B, C);                       -- our own type: only these 3 values
signal Etat_present, Etat_futur : Etat := A;
```
This is much easier to read than coding the states as bits ("00", "01"...). Vivado chooses the bits for you.

## Step 2: the 3 parts (same structure for every FSM)
```
 din ──► [2) next state logic] ──Etat_futur──► [1) state register] ──Etat_present──┬──► [3) output] ──► dout
              ▲                                      ▲ CLK, reset                  │
              └──────────────────────────────────────────────────────────────────────┘
```
**1) The state register** (sequential, the only part with the clock):
```vhdl
process (CLK, reset)
begin
    if reset = '1' then
        Etat_present <= A;
    elsif CLK'event and CLK = '1' then
        Etat_present <= Etat_futur;
    end if;
end process;
```
**2) The next state** (combinational, no clock): one `when` per state, one `if` per arrow of the diagram.
```vhdl
process (din, Etat_present)
begin
    case Etat_present is
        when A => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
        when B => if din = '0' then Etat_futur <= C; else Etat_futur <= B; end if;
        when C => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
    end case;
end process;
```
(No `when others` is needed here because the type `Etat` only has these values, and all of them are listed.)

**3) The output**: this is the only difference between Mealy and Moore.
| Mealy | Moore |
|---|---|
| `dout <= '1' when (Etat_present = C and din = '1') else '0';` | `dout <= '1' when Etat_present = D else '0';` |
| depends on the state **and** the input | depends on the state **only** |
| 3 states | 4 states (needs D to "remember" that 101 was seen) |
| dout reacts during the last bit | dout appears **one clock later**, and stays 1 for a full clock period |

To go from the diagram to the code: each **circle** becomes a `when`, each **arrow** becomes an `if din = ...`.

## The testbench: 2 fixes to the TP code
The TP gives the 3 processes (clk, reset, din). Two problems, both fixed in the provided files:
1. `CLK_TB <= not CLK_TB;` with no start value: `not 'U'` = `'U'`, so the clock never starts. Fix: `signal CLK_TB : STD_LOGIC := '0';`
2. The clock period is 100 ns (`wait for 50ns` twice), but din changes every **10 ns**. The machine only looks at din on rising edges, so it would miss 9 bits out of 10. Fix: din changes every `clk_period` (100 ns), shifted by 25 ns so it never changes exactly on an edge.

`constant clk_period : time := 100 ns;` gives a name to a fixed value.

## Expected waveform (input 0 0 1 0 1 0 1 1 0 1)
```
bit  :   1   2   3   4   5   6   7   8   9  10  (after)
din  :   0   0   1   0   1   0   1   1   0   1
Mealy:   0   0   0   0   1   0   1   0   0   1        <- 1 during the last "1" of 101
Moore:   0   0   0   0   0   1   0   1   0   0    1   <- the same 1s, one clock later
```
The detector also finds **overlapping** sequences: `10101` contains 101 twice.
Tip: add `Etat_present` to the waveform (Scope window > DUT > drag Etat_present into the wave). You will see the state names A, B, C, D.

## On the board
The board clock is 100 MHz: far too fast to enter bits by hand. `IO_Constraints.xdc` uses a **button as the clock**:
* SW0 = din, **BTNC** = one clock edge per press, **BTNU** = reset, LD0 = dout.
* Enter 1, 0, 1: SW0 up + press BTNC, SW0 down + press BTNC, SW0 up + press BTNC → LD0 lights.
  * Mealy: LD0 lights as soon as SW0 goes up after `10` (before you press). It depends on the input directly.
  * Moore: LD0 lights only after the 3rd press.
* `set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets CLK_IBUF]` is needed because a button is not wired to a clock pin of the FPGA. Without it, implementation stops with an error.
* A mechanical button can "bounce" (one press seen as 2 or 3 edges). If the machine sometimes skips a step, that is the reason, not your code.

## What you learned
* `type Etat is (...)` to name states.
* FSM = 1 clocked process (register) + 1 combinational process (next state) + output logic.
* Mealy: output = f(state, input). Moore: output = f(state).
