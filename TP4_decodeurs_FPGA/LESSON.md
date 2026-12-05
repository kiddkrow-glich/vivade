# TP4: decoders, and your first circuits on the Basys 3 board

**Goal:** the `case` statement, reusing a block (3→8 from 2→4), and the full flow down to the real FPGA: pins (`.xdc`) → bitstream → program the board.

## Files
| Part | Design | Test | Board pins |
|---|---|---|---|
| 1 | `dec_2x4.vhd` | `dec_2x4_TB.vhd` | `IO_Constraints_dec_2x4.xdc` |
| 2 | `dec_3x8.vhd` (uses dec_2x4) | `dec_3x8_TB.vhd` + `input.txt` → `output.txt` | `IO_Constraints_dec_3x8.xdc` |
| 3.1 | `add_4bit.vhd` | (tested in TP2) | `IO_Constraints_add_4bit.xdc` |
| 3.2 | `mult_2bit.vhd` | (tested in TP2) | `IO_Constraints_mult_2bit.xdc` |

**One Vivado project per board design is simplest** (or change Set as Top **and** enable only the matching `.xdc`: right-click the other `.xdc` files > Disable File). Only one top and one `.xdc` can be active at a time.

---

## Part 1: decoder 2→4 with `case`
A decoder turns a binary number into "one wire out of N": e_in = `10` (2) lights s_out(2).
G is an enable that is **active low**: G = 1 turns everything off.
```vhdl
process (G, e_in)              -- everything we READ goes in the list
begin
    if G = '1' then
        s_out <= "0000";
    else
        case e_in is
            when "00"   => s_out <= "0001";
            when "01"   => s_out <= "0010";
            when "10"   => s_out <= "0100";
            when "11"   => s_out <= "1000";
            when others => s_out <= "0000";   -- required by VHDL
        end case;
    end if;
end process;
```
* This process has **no clock**: it is combinational. Its sensitivity list must contain **every signal it reads** (G and e_in). If you forget one, simulation and hardware will not match.
* `when others` is required: a `STD_LOGIC` can also be `'U'`, `'X'`... so "00/01/10/11" do not cover every case.

Simulate with `dec_2x4_TB` (set as top): expect `0000`, then `0001 0010 0100 1000`.

### Put it on the board (TP steps a to h)
1. **Open Elaborated Design > I/O Ports** window (bottom). For each port pick the **Package Pin** and set **I/O Std = LVCMOS33**, exactly like the TP figure:
   G → V17 (SW0), e_in[0] → V16 (SW1), e_in[1] → W16 (SW2), s_out[0..3] → U16, E19, U19, V19 (LD0..LD3).
2. **Save** (Ctrl+S) → name `IO_Constraints`. Vivado writes an `.xdc` file. Open it: it must look like `IO_Constraints_dec_2x4.xdc` from this folder. Or skip steps 1 and 2 and just add that file as a constraint.
   ```
   set_property -dict { PACKAGE_PIN V17 IOSTANDARD LVCMOS33 } [get_ports {G}]
   ```
   = "port G goes to pin V17, at 3.3 V".
3. **Generate Bitstream** (a few minutes), then **Open Implemented Design** if you want to see where your logic landed in the FPGA (Device window).
4. **Open Hardware Manager > Open Target > Auto Connect > Program Device** → `<project>.runs/impl_1/Dec_2x4.bit`.
5. Test: SW0 up = G = 1 = all LEDs off. SW0 down: SW2 SW1 choose which of LD0..LD3 is lit.

## Part 2: decoder 3→8 from a decoder 2→4
The logigramme in the TP: the 2→4 decodes the 2 low bits, and the high bit e_in(2) chooses the **lower** or the **upper** group of 4 outputs, using AND gates:
```vhdl
DEC : Dec_2x4 port map (G => G, e_in => e_in(1 downto 0), s_out => y);
s_out(0) <= y(0) and not e_in(2);     -- lower half when e_in(2) = 0
...
s_out(4) <= y(0) and e_in(2);         -- upper half when e_in(2) = 1
...
```
`e_in(1 downto 0)` is a **slice**: only bits 1 and 0 of the bus.

Testbench `dec_3x8_TB`: each line of `input.txt` is `G e_in`, and `read()` reads one `STD_LOGIC` and then a 3-bit vector. The instance is named `dec_3_8`, as the TP asks. Result in `output.txt`:
```
G = 1  e_in = 001  s_out = 00000000
G = 0  e_in = 000  s_out = 00000001
G = 0  e_in = 110  s_out = 01000000
G = 0  e_in = 111  s_out = 10000000
...
```
Board: `IO_Constraints_dec_3x8.xdc`: G = SW0, e_in = SW3 SW2 SW1, s_out = LD7..LD0.

## Part 3: adder and multiplier on the board
Same files as TP2 part 4 (`numeric_std`). Only the pins are new:
* **Adder**: A = SW3..SW0, B = SW7..SW4, sum = LD4..LD0. Example: SW0 + SW4 up → 1 + 1 = 2 → LD1 lit.
* **Multiplier**: A = SW1 SW0, B = SW3 SW2, product = LD3..LD0. Example: all 4 up → 3 × 3 = 9 = `1001` → LD3 and LD0 lit.

## What you learned
* `case ... when ... when others ... end case;` inside a process.
* A combinational process must list every signal it reads.
* `.xdc` = which FPGA pin each port goes to, plus the voltage standard (LVCMOS33).
* The flow: Synthesis → Implementation → Bitstream → Program Device.
