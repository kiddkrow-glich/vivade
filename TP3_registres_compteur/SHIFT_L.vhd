-- TP3 Partie 3 : 4-bit shift register, shifting to the LEFT, built with 4 BASCULE_D.
--
--   [D Q] <- [D Q] <- [D Q] <- [D Q] <- DATA
--    Q(3)     Q(2)     Q(1)     Q(0)
--
-- Same as SHIFT_R, only the wiring direction changes: DATA enters at Q(0).

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SHIFT_L is
    Port ( DATA : in  STD_LOGIC;
           CLK  : in  STD_LOGIC;
           Q    : out STD_LOGIC_VECTOR (3 downto 0));
end SHIFT_L;

architecture Structural of SHIFT_L is

    component BASCULE_D is
        Port ( D   : in  STD_LOGIC;
               CLK : in  STD_LOGIC;
               Q   : out STD_LOGIC);
    end component;

    signal R : STD_LOGIC_VECTOR (3 downto 0);

begin
    FF0 : BASCULE_D port map (D => DATA, CLK => CLK, Q => R(0));
    FF1 : BASCULE_D port map (D => R(0), CLK => CLK, Q => R(1));
    FF2 : BASCULE_D port map (D => R(1), CLK => CLK, Q => R(2));
    FF3 : BASCULE_D port map (D => R(2), CLK => CLK, Q => R(3));

    Q <= R;
end Structural;
