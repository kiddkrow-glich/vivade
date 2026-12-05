# Exam memo: memorize the TP codes, then modify them

The exam = one of the 6 TPs, probably with a change. So you need two things:
1. know each TP code by heart,
2. know **which line to touch** for each likely change.

## 1. How to memorize (20 min per TP)

Every file is **90 % the same skeleton**. Learn it once:

```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
-- use IEEE.NUMERIC_STD.ALL;           only if you use + or *

entity NAME is
    Port ( X : in  STD_LOGIC;
           Y : out STD_LOGIC);         -- no ";" on the last port
end NAME;

architecture Behavioral of NAME is
    -- component ... end component;    only if you place other blocks
    -- signal ... ;                    internal wires
begin
    -- THE HEART: the few lines below
end Behavioral;
```

Then for each TP you only memorize **the heart** (section 2). That's 2 to 15 lines per TP.

The routine for each TP:
1. Read the heart **out loud**, saying what each line does ("R1 takes R0 at each edge...").
2. Cover it. Write it **on paper**.
3. Check. Fix in red what you missed.
4. Again tomorrow, then the day before the exam. 3 times is enough.

On paper, not on the PC: that's how the exam works too when Vivado autocomplete isn't helping.

Exam trick: in Vivado, **Tools > Language Templates > VHDL** has ready-made skeletons (process with clock, case, ...). Useful if you forget the syntax.

---

## 2. The heart of each TP + the changes they can ask

### TP1: half adder / full adder
```vhdl
S <= A xor B;                 R <= A and B;                              -- half adder
S <= A xor B xor Cin;         Cout <= (A and B) or (Cin and (A xor B));  -- full adder
```
| If they ask | Change |
|---|---|
| half **subtractor** (D = A − B) | `D <= A xor B;` `Bout <= (not A) and B;` |
| full subtractor | `D <= A xor B xor Bin;` `Bout <= ((not A) and B) or ((not (A xor B)) and Bin);` |
| another gate | just the operator: `and or nand nor xor xnor not` |

### TP2: full adder from 2 half adders, N-bit adder, multiplier
```vhdl
-- full_adder: 2 Half_ADD + 1 OR
HA1 : Half_ADD port map (A => A,  B => B,   S => s1, C => c1);
HA2 : Half_ADD port map (A => s1, B => Cin, S => S,  C => c2);
Cout <= c1 or c2;

-- rca_4bit: chain of full_adder
C(0) <= '0';
stages : for i in 0 to N-1 generate
    FA : full_adder port map (A => A(i), B => B(i), Cin => C(i), S => S(i), Cout => C(i+1));
end generate;
S(N) <= C(N);

-- add_4bit / mult_2bit (numeric_std)
S <= std_logic_vector( unsigned('0' & A) + unsigned('0' & B) );
P <= std_logic_vector( unsigned(A) * unsigned(B) );
```
| If they ask | Change |
|---|---|
| **8-bit** ripple adder | `generic (N : INTEGER := 8)`. Nothing else in rca_4bit. |
| 8-bit adder with numeric_std | A, B: `(7 downto 0)`, S: `(8 downto 0)`. The formula stays. |
| a **carry in** Cin | `C(0) <= Cin;` (and add `Cin : in STD_LOGIC` to the entity) |
| **subtractor** with numeric_std | `S <= std_logic_vector( unsigned(A) - unsigned(B) );` S has the size of A |
| **3-bit** multiplier | A, B: `(2 downto 0)`, P: `(5 downto 0)`. Rule: product size = size A + size B. |

### TP3: shift registers, 8x8 register, counter
```vhdl
-- BASCULE_D
process (CLK)
begin
    if CLK'event and CLK = '1' then
        Q <= D;
    end if;
end process;

-- SHIFT_R: 4 flip-flops in a chain on signal R, then Q <= R;
FF3 : BASCULE_D port map (D => DATA, CLK => CLK, Q => R(3));
FF2 : BASCULE_D port map (D => R(3), CLK => CLK, Q => R(2));
FF1 : BASCULE_D port map (D => R(2), CLK => CLK, Q => R(1));
FF0 : BASCULE_D port map (D => R(1), CLK => CLK, Q => R(0));

-- Shift_reg_8x8
process (CLK, Reset)
begin
    if Reset = '1' then
        R0 <= "00000000"; R1 <= "00000000"; R2 <= "00000000"; R3 <= "00000000";
    elsif CLK'event and CLK = '1' then
        R0 <= Din; R1 <= R0; R2 <= R1; R3 <= R2;
    end if;
end process;

-- COUNT_8: JK with J=K='1' toggles. Each FF is clocked by the Qn of the one before.
FF0 : BASCULE_JK port map (J => '1', K => '1', CLK => CLK,    RESET => RESET, Q => Qi(0), Qn => Qni(0));
FF1 : BASCULE_JK port map (J => '1', K => '1', CLK => Qni(0), RESET => RESET, Q => Qi(1), Qn => Qni(1));
FF2 : BASCULE_JK port map (J => '1', K => '1', CLK => Qni(1), RESET => RESET, Q => Qi(2), Qn => Qni(2));
```
| If they ask | Change |
|---|---|
| shift **left** instead of right | reverse the chain: DATA goes into R(0), R(0) → R(1) → R(2) → R(3) (that's SHIFT_L) |
| **8** flip-flops | R and Q: `(7 downto 0)`, 8 lines (or a `for i in ... generate`) |
| **falling** edge | `CLK = '0'` instead of `CLK = '1'` |
| reset **active low** | `if Reset = '0' then` |
| **synchronous** reset | `process (CLK)` only, and the `if Reset` goes **inside** the edge: see DFF_RAZ in TP6 |
| an **enable** EN | inside the edge: `if EN = '1' then ... end if;` |
| **5** registers instead of 4 | add `R4`, `Dout4`, the line `R4 <= R3;` and `R4 <= "00000000";` in the reset |
| counter **mod 16** (0 to 15) | Q, Qi, Qni: `(3 downto 0)`, add `FF3` clocked by `Qni(2)` |
| counter that counts **down** | clock each FF with `Qi(...)` instead of `Qni(...)` |

### TP4: decoders
```vhdl
-- Dec_2x4
process (G, e_in)
begin
    if G = '1' then
        s_out <= "0000";
    else
        case e_in is
            when "00"   => s_out <= "0001";
            when "01"   => s_out <= "0010";
            when "10"   => s_out <= "0100";
            when "11"   => s_out <= "1000";
            when others => s_out <= "0000";
        end case;
    end if;
end process;

-- Dec_3x8 = one Dec_2x4 + e_in(2) picks the low or high half
DEC : Dec_2x4 port map (G => G, e_in => e_in(1 downto 0), s_out => y);
s_out(0) <= y(0) and not e_in(2);   -- ... same for 1, 2, 3
s_out(4) <= y(0) and e_in(2);       -- ... same for 5, 6, 7
```
| If they ask | Change |
|---|---|
| G **active low** (enabled when G = 0) | `if G = '0' then` |
| outputs **active low** | invert every value: `"1110"`, `"1101"`, `"1011"`, `"0111"`, and `"1111"` when off |
| 3→8 **without** the component | same process as Dec_2x4 with 8 `when` lines: `"000" => "00000001"` ... |
| other switches / LEDs | only the `.xdc`: change `PACKAGE_PIN` (pin table in the main README) |

### TP5: "101" detector
The 3 parts never change. Only the `case` and the `dout` line change.
```vhdl
type Etat is (A, B, C);
signal Etat_present, Etat_futur : Etat := A;

-- 1) register (copy as is)
process (CLK, reset)
begin
    if reset = '1' then
        Etat_present <= A;
    elsif CLK'event and CLK = '1' then
        Etat_present <= Etat_futur;
    end if;
end process;

-- 2) next state: one "when" per circle, one "if" per arrow
process (din, Etat_present)
begin
    case Etat_present is
        when A => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
        when B => if din = '0' then Etat_futur <= C; else Etat_futur <= B; end if;
        when C => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
    end case;
end process;

-- 3) output
dout <= '1' when (Etat_present = C and din = '1') else '0';   -- Mealy
-- dout <= '1' when Etat_present = D else '0';                -- Moore (4 states A B C D)
```
**The most likely change: another sequence.** Recipe:
1. One state per "how much of the sequence I have so far". For "110": A = nothing, B = "1", C = "11".
   Mealy: as many states as bits. Moore: one more (the last state = "found").
2. For each state and each value of din, ask: "with this new bit, what is the **longest end** of what I received that is still a **start** of the sequence?" That's the next state.
3. Mealy: dout = 1 on the last state **and** the last bit. Moore: dout = 1 on the extra state.

Example "110", Mealy:
```vhdl
when A => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
when B => if din = '1' then Etat_futur <= C; else Etat_futur <= A; end if;
when C => if din = '1' then Etat_futur <= C; else Etat_futur <= A; end if;
...
dout <= '1' when (Etat_present = C and din = '0') else '0';
```
Moore version: `type Etat is (A, B, C, D);`, C on `'0'` goes to D, D on `'1'` goes to B, on `'0'` to A, `dout <= '1' when Etat_present = D`. (Full file: `corriges/ex6_det110.vhd`.)

| Other changes | Change |
|---|---|
| reset active low | `if reset = '0' then` |
| **no overlap** (101 01 counts once) | after a detection, go back to A: Mealy `when C =>` on `'1'` → `A`. Moore `when D =>` on `'0'` → `A` |

### TP6: flip-flops and LFSR
```vhdl
-- DFF_RAZ: synchronous reset (inside the edge)
process (CLK)
begin
    if CLK'event and CLK = '1' then
        if RAZ = '0' then Qint <= '0';
        else              Qint <= D;
        end if;
    end if;
end process;
Q <= Qint; Qn <= not Qint;

-- DFF_RS: asynchronous Set/Reset (before the edge, in the sensitivity list)
process (CLK, Set, Reset)
begin
    if Reset = '0' then    Qint <= '0';
    elsif Set = '0' then   Qint <= '1';
    elsif CLK'event and CLK = '1' then
        Qint <= D;
    end if;
end process;

-- LFSR
set_n(0)            <= '1';
reset_n(0)          <= START;
set_n(7 downto 1)   <= (others => START);
reset_n(7 downto 1) <= "1111111";
d_in(0)          <= etat(2) xor etat(7);      -- the polynomial
d_in(7 downto 1) <= etat(6 downto 0);         -- the shift
ffs : for i in 0 to 7 generate
    FF : DFF_RS port map (D => d_in(i), Set => set_n(i), Reset => reset_n(i),
                          CLK => CLK, Q => etat(i), Qn => open);
end generate;
S <= etat;
```
| If they ask | Change |
|---|---|
| **another polynomial** | only the `d_in(0)` line. Rule: **xᵏ → etat(k−1)**. Example 1 + x² + x³ + x⁴ + x⁸ → `etat(1) xor etat(2) xor etat(3) xor etat(7)` |
| **another start value** | per bit: must start at **1** → `Set = START`, `Reset = '1'`. Must start at **0** → `Set = '1'`, `Reset = START`. |
| a **4-bit** LFSR (1 + x³ + x⁴) | every `7` becomes `3`: vectors `(3 downto 0)`, `for i in 0 to 3`, `d_in(3 downto 1) <= etat(2 downto 0)`, `d_in(0) <= etat(2) xor etat(3)`, `reset_n(3 downto 1) <= "111"`. Max period 2⁴ − 1 = 15. |
| synchronous reset instead | use DFF_RAZ in the generate (no Set) |

---

## 3. When you change the entity, change it everywhere
If you add a port or change a size, the **same** change goes into:
1. the `entity` of the file,
2. every `component` declaration of it (in the bigger block **and** in the testbench),
3. the testbench signals (`signal A_TB : STD_LOGIC_VECTOR (7 downto 0);`),
4. the `.xdc` if it goes on the board (one line per bit).

Forgetting 2 or 3 is the number one exam error.
