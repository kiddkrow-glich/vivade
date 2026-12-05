-- TP1 : additionneur complet (Full Adder)
-- Adds three bits: A, B and the incoming carry Cin.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Full_ADD is
    Port ( A    : in  STD_LOGIC;
           B    : in  STD_LOGIC;
           Cin  : in  STD_LOGIC;   -- carry coming from the previous stage
           S    : out STD_LOGIC;   -- sum
           Cout : out STD_LOGIC);  -- carry going to the next stage
end Full_ADD;

architecture Behavioral of Full_ADD is
begin
    -- Logic equations of the full adder:
    --   S    = A xor B xor Cin
    --   Cout = A.B + Cin.(A xor B)
    S    <= A xor B xor Cin;
    Cout <= (A and B) or (Cin and (A xor B));
end Behavioral;
