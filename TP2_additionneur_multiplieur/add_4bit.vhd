-- TP2 Partie 4 : the same 4-bit adder, but written with the numeric_std package.
-- numeric_std knows how to do "+" and "*" on numbers, so we don't build gates ourselves.
-- Same ports as rca_4bit, so rca_4bit_TB can test it too (just change the component name).

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;        -- gives the types UNSIGNED / SIGNED and + - * on them

entity add_4bit is
    Port ( A : in  STD_LOGIC_VECTOR (3 downto 0);
           B : in  STD_LOGIC_VECTOR (3 downto 0);
           S : out STD_LOGIC_VECTOR (4 downto 0));
end add_4bit;

architecture Behavioral of add_4bit is
begin
    -- A STD_LOGIC_VECTOR is just "wires"; VHDL does not know it is a number.
    --   unsigned(A)            -> "please treat these wires as a positive number"
    --   '0' & A                -> add a 0 in front (5 bits) so the carry has room  (& = glue bits)
    --   std_logic_vector(...)  -> turn the number back into wires for the output
    S <= std_logic_vector( unsigned('0' & A) + unsigned('0' & B) );
end Behavioral;
