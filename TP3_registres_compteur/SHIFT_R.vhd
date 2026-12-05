-- TP3 Partie 2 : 4-bit shift register, shifting to the RIGHT, built with 4 BASCULE_D.
--
--   DATA -> [D Q] -> [D Q] -> [D Q] -> [D Q]
--            Q(3)     Q(2)     Q(1)     Q(0)
--
-- At each rising edge, every bit moves one place to the right and DATA enters on the left.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SHIFT_R is
    Port ( DATA : in  STD_LOGIC;
           CLK  : in  STD_LOGIC;
           Q    : out STD_LOGIC_VECTOR (3 downto 0));
end SHIFT_R;

architecture Structural of SHIFT_R is

    component BASCULE_D is
        Port ( D   : in  STD_LOGIC;
               CLK : in  STD_LOGIC;
               Q   : out STD_LOGIC);
    end component;

    -- Internal copy of the register. Why? In VHDL you are NOT allowed to read an "out"
    -- port (Q) inside the architecture, and each flip-flop needs to read the previous one.
    signal R : STD_LOGIC_VECTOR (3 downto 0);

begin
    FF3 : BASCULE_D port map (D => DATA, CLK => CLK, Q => R(3));
    FF2 : BASCULE_D port map (D => R(3), CLK => CLK, Q => R(2));
    FF1 : BASCULE_D port map (D => R(2), CLK => CLK, Q => R(1));
    FF0 : BASCULE_D port map (D => R(1), CLK => CLK, Q => R(0));

    Q <= R;
end Structural;
