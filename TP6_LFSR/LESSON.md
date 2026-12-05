# TP6: synchronous/asynchronous reset and the LFSR (pseudo-random generator)

**Goal:** see the difference between a synchronous and an asynchronous reset, then build an 8-bit LFSR from 8 flip-flops using `generate`, and put it on the board.

## Files
| Part | Design | Testbench |
|---|---|---|
| 1 | `DFF_RAZ.vhd` (synchronous reset) | `DFF_RAZ_TB.vhd` |
| 1 | `DFF_RS.vhd` (asynchronous Set/Reset) | `DFF_RS_TB.vhd` (the TP processes) |
| 2 | `LFSR.vhd` (P = 1 + x³ + x⁸) | `LFSR_TB.vhd` → `output_file.txt` |
| 2 Q2 | `LFSR_max.vhd` (primitive polynomial) | same testbench |
| 3 | | `IO_Constraints.xdc` |

---

## Part 1: synchronous vs asynchronous
| `DFF_RAZ`: synchronous RAZ (active low) | `DFF_RS`: asynchronous Set/Reset (active low) |
|---|---|
| `process (CLK)` | `process (CLK, Set, Reset)` |
| the reset is tested **inside** the clock edge | the reset is tested **before** the clock edge |
| Q goes to 0 at the **next rising edge** | Q goes to 0 **immediately** |

```vhdl
-- synchronous                        -- asynchronous
if CLK'event and CLK = '1' then       if Reset = '0' then    Qint <= '0';
    if RAZ = '0' then Qint <= '0';    elsif Set = '0' then   Qint <= '1';
    else              Qint <= D;      elsif CLK'event and CLK = '1' then
    end if;                               Qint <= D;
end if;                               end if;
```
"Active low" = the action happens when the signal is `'0'`.
`Qn <= not Qint;` gives the inverted output (that is why we need the internal `Qint`).

**DFF_RAZ_TB**: RAZ goes to 0 at 360 ns, but Q falls only at the edge at 400 ns.
**DFF_RS_TB** (TP processes): Reset is active from 40 to 220 ns → Q = 0 straight away. Set is active from 250 to 520 ns → Q = 1 straight away. Afterwards Q follows D at each rising edge.
These processes have no final `wait;`, so they start again from the top: the pattern repeats every 1000 ns.

## Part 2: the LFSR
A shift register whose input is an **XOR of some of its own bits**. The sequence looks random but repeats: a **pseudo-random** generator.

Figure 2 (P(x) = 1 + x³ + x⁸): the bits move S0 → S1 → … → S7, and the new S0 = **S2 xor S7**.
Rule to go from the polynomial to the wires: the term **xᵏ ↔ output of flip-flop k−1** (x³ → S2, x⁸ → S7).

```vhdl
d_in(0)          <= etat(2) xor etat(7);    -- feedback
d_in(7 downto 1) <= etat(6 downto 0);       -- shift: FF i receives FF i-1

ffs : for i in 0 to 7 generate              -- 8 flip-flops in 5 lines
    FF : DFF_RS port map (D => d_in(i), Set => set_n(i), Reset => reset_n(i),
                          CLK => CLK, Q => etat(i), Qn => open);
end generate;
```
* `open` = "this output is not connected".
* `(others => START)` = a vector whose bits are all equal to START.

### START: why "11111110"?
If all bits were 0, then 0 xor 0 = 0 forever: the LFSR would be **stuck**. So START loads a non-zero value through the asynchronous Set/Reset:
| | FF0 | FF1..FF7 | result |
|---|---|---|---|
| START = '0' | Set=1, Reset=0 → **0** | Set=0, Reset=1 → **1** | S = `11111110` (frozen) |
| START = '1' | Set=1, Reset=1 | Set=1, Reset=1 | runs normally |

⚠ (the TP's "Attention"): in the testbench START must be `'0'` **first** (to load the value) and **then** `'1'`. If it stays at 0, the register never moves. If it starts at 1, the flip-flops start at 0 and stay stuck at `00000000`.

### Result: how many values?
Run `LFSR_TB` for **3000 ns** (more than 256 clocks × 10 ns). The Tcl Console prints:
```
LFSR back to 11111110 after 217 clocks
LFSR_max back to 11111110 after 255 clocks
```
and `output_file.txt` lists every state:
```
1  LFSR = 11111100  LFSR_max = 11111100
2  LFSR = 11111000  LFSR_max = 11111001
3  LFSR = 11110001  LFSR_max = 11110010
...
```
**Interpretation:** with 1 + x³ + x⁸ the LFSR produces only **217** different values, not the maximum 2⁸ − 1 = 255. The polynomial is **not primitive**, so the sequence goes round a shorter loop. (255 and not 256 because `00000000` is never reached: it would block the register.)

### Question 2: maximum length
Matlab `primpoly(8)` gives the primitive polynomial **1 + x² + x³ + x⁴ + x⁸**. With the same rule (xᵏ → S(k−1)), only one line changes:
```vhdl
d_in(0) <= etat(1) xor etat(2) xor etat(3) xor etat(7);
```
That is `LFSR_max.vhd`: **255** values, the maximum.

## Part 3: on the board
`IO_Constraints.xdc`: CLK = W5 (100 MHz oscillator), START = SW0, S = LD0..LD7.
For a real clock you **must** declare its frequency, otherwise Vivado cannot check timing:
```
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports {CLK}]
```
(period 10 ns = 100 MHz, high from 0 to 5 ns; this line comes from Digilent's Basys-3-Master.xdc.)

What you will see:
* SW0 down → LEDs show `11111110` (LD0 off, the others on).
* SW0 up → at 100 MHz the LEDs change 100 million times per second, so they all look **half-lit**. The circuit works, your eyes are just too slow.
* To **see** the sequence: at the bottom of the `.xdc`, comment out the 2 W5 lines with `#` and uncomment the 2 BTNC lines. Each press on BTNC = one step (same trick as TP5).

## What you learned
* Synchronous reset: inside the edge. Asynchronous: before the edge, and in the sensitivity list.
* `generate` with real flip-flops, `open`, `(others => ...)`.
* An LFSR = shift register + XOR feedback. A primitive polynomial gives the maximum 2ᴸ − 1 values.
* A real clock pin needs `create_clock` in the `.xdc`.
