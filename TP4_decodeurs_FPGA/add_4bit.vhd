-- TP4 Partie 3.1 : adder, two 4-bit inputs, 5-bit output, with numeric_std (same as TP2 Partie 4).
-- On the board: A = switches SW3..SW0, B = switches SW7..SW4, S = LEDs LD4..LD0.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity add_4bit is
    Port ( A : in  STD_LOGIC_VECTOR (3 downto 0);
           B : in  STD_LOGIC_VECTOR (3 downto 0);
           S : out STD_LOGIC_VECTOR (4 downto 0));
end add_4bit;

architecture Behavioral of add_4bit is
begin
    S <= std_logic_vector( unsigned('0' & A) + unsigned('0' & B) );
end Behavioral;
