-- Exercice 1 : porte majorite. Y = 1 si au moins 2 entrees sur 3 valent 1.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity majorite is
    Port ( A, B, C : in  STD_LOGIC;
           Y       : out STD_LOGIC);
end majorite;

architecture Behavioral of majorite is
begin
    Y <= (A and B) or (A and C) or (B and C);
end Behavioral;
