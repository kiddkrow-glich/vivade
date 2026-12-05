-- TP2 Partie 2 : full adder built from 2 half adders + 1 OR gate (figure 3 of the TP).
-- This is a STRUCTURAL description: we connect small blocks together, like a schematic.
--
--   A ---|      |-- s1 ---|      |--- S
--        | HA1  |         | HA2  |
--   B ---|      |   Cin --|      |
--          |c1               |c2
--          +------ OR -------+---- Cout

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity full_adder is
    Port ( A    : in  STD_LOGIC;
           B    : in  STD_LOGIC;
           Cin  : in  STD_LOGIC;
           S    : out STD_LOGIC;
           Cout : out STD_LOGIC);
end full_adder;

architecture Structural of full_adder is

    component Half_ADD is
        Port ( A : in  STD_LOGIC;
               B : in  STD_LOGIC;
               S : out STD_LOGIC;
               C : out STD_LOGIC);
    end component;

    -- internal wires between the blocks
    signal s1, c1, c2 : STD_LOGIC;

begin
    HA1 : Half_ADD port map (A => A,  B => B,   S => s1, C => c1);
    HA2 : Half_ADD port map (A => s1, B => Cin, S => S,  C => c2);
    Cout <= c1 or c2;
end Structural;
