# TP3: sequential logic (flip-flops, shift registers, counter)

**Goal:** circuits with **memory**. Until now the outputs depended only on the inputs at that moment (combinational logic). Now they also depend on the past, and they change only on the **clock edge**.

## Files
| Part | Design | Testbench |
|---|---|---|
| 1 | `BASCULE_D.vhd` | `TP3_simple_TB.vhd` (tests parts 1, 2, 3 together) |
| 2 | `SHIFT_R.vhd` (4 × BASCULE_D) | same |
| 3 | `SHIFT_L.vhd` (4 × BASCULE_D) | same |
| 4 | `Shift_reg_8x8.vhd` | `Shift_reg_8x8_TB.vhd` + `input_file.txt` → `output_file.txt` |
| 5 | `BASCULE_JK.vhd`, `COUNT_8.vhd` | `COUNT_8_TB.vhd` |

---

## Part 1: the D flip-flop and the `process`
```vhdl
process (CLK)
begin
    if CLK'event and CLK = '1' then   -- rising edge
        Q <= D;
    end if;
end process;
```
* `process (CLK)`: this block wakes up each time CLK changes.
* `CLK'event and CLK = '1'`: CLK **just changed** and is now 1, so this is a rising edge. (You will also see `rising_edge(CLK)` elsewhere. It means the same thing; the course uses `CLK'event`.)
* There is **no `else`**: when there is no edge, Q is not assigned, so it **keeps its value**. That is the memory.

## The clock in a testbench
```vhdl
signal CLK_TB : STD_LOGIC := '0';   -- start value, or the clock stays 'U'
clk : process
begin
    wait for 10 ns;
    CLK_TB <= not CLK_TB;           -- 10 ns at 0, 10 ns at 1: period 20 ns
end process;                         -- no final "wait;" so it loops forever
```
A process with no sensitivity list loops forever. Here that is what we want.
In these testbenches the clock rises at 10, 30, 50 ns and the data changes at 0, 20, 40 ns, so data never changes exactly on an edge. That makes the waveform easy to read.

## Parts 2 and 3: shift registers (structural)
4 D flip-flops in a chain. Each one takes the output of its neighbour:
```vhdl
FF3 : BASCULE_D port map (D => DATA, CLK => CLK, Q => R(3));
FF2 : BASCULE_D port map (D => R(3), CLK => CLK, Q => R(2));
...
Q <= R;
```
**Why `R` and not `Q` directly?** VHDL does not allow you to *read* an `out` port inside the architecture, and FF2 needs to read FF3's output. So we work on an internal signal `R` and copy it to `Q` at the end. You will use this trick in every TP from now on.

SHIFT_L is the same with the chain reversed (DATA enters at bit 0).

**Run `TP3_simple_TB`** (input bits 1, 0, 1, 1, 0, 0...). After 4 clock edges:
* `Q_D` = the last bit (1)
* `Q_R` = `1101` (newest bit on the left, shifting right)
* `Q_L` = `1011` (newest bit on the right, shifting left)

Before 4 edges you will see `U` in the registers: they have not received a value yet. That is normal.

## Part 4: 8-bit wide register with asynchronous reset
Same idea, but each stage holds 8 bits, written with one process:
```vhdl
process (CLK, Reset)            -- Reset is in the list: it acts without a clock edge
begin
    if Reset = '1' then          -- 1st: reset (asynchronous)
        R0 <= "00000000"; ...
    elsif CLK'event and CLK = '1' then
        R0 <= Din;
        R1 <= R0;                -- takes the OLD R0 (signals update at the end of the process)
        R2 <= R1;
        R3 <= R2;
    end if;
end process;
```
**Asynchronous** reset = it is checked *before* the clock, and Reset is in the sensitivity list, so it acts immediately.

`output_file.txt` shows each value moving down one stage per clock:
```
Din=00010101  Dout0=00010101  Dout1=00000000  Dout2=00000000  Dout3=00000000
Din=00101011  Dout0=00101011  Dout1=00010101  Dout2=00000000  Dout3=00000000
Din=00100000  Dout0=00100000  Dout1=00101011  Dout2=00010101  Dout3=00000000
Din=00001000  Dout0=00001000  Dout1=00100000  Dout2=00101011  Dout3=00010101
...
after Reset: Dout0=00000000  Dout3=00000000
```
The testbench uses `wait until CLK_TB'event and CLK_TB = '1';` to wait for the next rising edge.

## Part 5: asynchronous modulo-8 counter with JK flip-flops
**JK flip-flop**: J=1, K=1 makes it **toggle** (0→1→0→1) at each edge. Written with `if / elsif` on J and K.

**Ripple (asynchronous) counter**: 3 JK flip-flops with J = K = 1, but each one is clocked by the **previous one**:
```vhdl
FF0 : ... CLK => CLK    ...   -- toggles at every clock
FF1 : ... CLK => Qni(0) ...   -- toggles when Q0 goes 1 -> 0
FF2 : ... CLK => Qni(1) ...   -- toggles when Q1 goes 1 -> 0
```
That is binary counting: a bit flips when the bit to its right goes from 1 to 0. 3 bits → 8 values → modulo 8.
"Asynchronous" because the flip-flops do not share the same clock: the change ripples from one to the next.
`J => '1'` in a port map connects the pin to a constant.

`COUNT_8_TB`: set Q_TB to **Radix > Unsigned Decimal**. You see 0 1 2 3 4 5 6 7 0 1 ..., and a jump back to 0 when RESET_TB pulses.

## What you learned
* `process` + `CLK'event and CLK = '1'` = flip-flop (memory).
* No `else` = keep the value.
* Internal signal + `Q <= R;` because an `out` port cannot be read.
* Asynchronous reset: in the sensitivity list and tested first.
* In a process, signals take their new value at the end, which is what makes shifting work.
