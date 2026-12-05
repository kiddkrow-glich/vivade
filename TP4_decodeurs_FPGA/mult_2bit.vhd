-- TP4 Partie 3.2 : multiplier, two 2-bit inputs, 4-bit output, with numeric_std (same as TP2).
-- On the board: A = SW1..SW0, B = SW3..SW2, P = LEDs LD3..LD0.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mult_2bit is
    Port ( A : in  STD_LOGIC_VECTOR (1 downto 0);
           B : in  STD_LOGIC_VECTOR (1 downto 0);
           P : out STD_LOGIC_VECTOR (3 downto 0));
end mult_2bit;

architecture Behavioral of mult_2bit is
begin
    P <= std_logic_vector( unsigned(A) * unsigned(B) );
end Behavioral;
