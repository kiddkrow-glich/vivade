-- TP3 Partie 5 (part b) : ASYNCHRONOUS modulo-8 counter (0,1,2,...,7,0,...) with 3 JK flip-flops.
--
-- All JK have J = K = '1' -> each one TOGGLES at each rising edge of its own clock.
-- "Asynchronous" (= ripple counter) means the flip-flops do NOT share the same clock:
--   FF0 is clocked by CLK
--   FF1 is clocked by Qn(0)  -> Qn0 rises when Q0 falls (1->0) -> Q1 toggles
--   FF2 is clocked by Qn(1)  -> same thing with Q1
-- This is exactly how you count in binary: a bit changes when the bit to its right goes 1 -> 0.
-- 3 flip-flops -> 2^3 = 8 states -> modulo 8 for free.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity COUNT_8 is
    Port ( CLK   : in  STD_LOGIC;
           RESET : in  STD_LOGIC;                       -- '1' = counter back to 0
           Q     : out STD_LOGIC_VECTOR (2 downto 0));  -- the count, 0 to 7
end COUNT_8;

architecture Structural of COUNT_8 is

    component BASCULE_JK is
        Port ( J, K, CLK, RESET : in  STD_LOGIC;
               Q, Qn            : out STD_LOGIC);
    end component;

    signal Qi, Qni : STD_LOGIC_VECTOR (2 downto 0);

begin
    FF0 : BASCULE_JK port map (J => '1', K => '1', CLK => CLK,    RESET => RESET, Q => Qi(0), Qn => Qni(0));
    FF1 : BASCULE_JK port map (J => '1', K => '1', CLK => Qni(0), RESET => RESET, Q => Qi(1), Qn => Qni(1));
    FF2 : BASCULE_JK port map (J => '1', K => '1', CLK => Qni(1), RESET => RESET, Q => Qi(2), Qn => Qni(2));

    Q <= Qi;
end Structural;
