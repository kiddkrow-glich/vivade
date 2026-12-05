-- TP2 Partie 1 : demi-additionneur (same as TP1, but the carry is called C here,
-- because the testbench given in the TP uses the name C).

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Half_ADD is
    Port ( A : in  STD_LOGIC;
           B : in  STD_LOGIC;
           S : out STD_LOGIC;
           C : out STD_LOGIC);
end Half_ADD;

architecture Behavioral of Half_ADD is
begin
    S <= A xor B;
    C <= A and B;
end Behavioral;
