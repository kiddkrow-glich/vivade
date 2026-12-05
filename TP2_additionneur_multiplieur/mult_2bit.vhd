-- TP2 Partie 4 : multiplier, 2-bit inputs, 4-bit output, with numeric_std.
-- Biggest case: 3 x 3 = 9 = "1001" -> 4 bits are always enough.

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
    -- With numeric_std, (2 bits) * (2 bits) automatically gives 2+2 = 4 bits.
    P <= std_logic_vector( unsigned(A) * unsigned(B) );
end Behavioral;
