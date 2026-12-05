-- TP1 : demi-additionneur (Half Adder)
-- Adds two bits A and B. S = sum bit, R = carry bit ("retenue").

library IEEE;                      -- the IEEE library...
use IEEE.STD_LOGIC_1164.ALL;       -- ...gives us the type STD_LOGIC ('0', '1', 'U', 'X', 'Z'...)

-- ENTITY = the outside of the box: its name and its pins (ports).
entity Half_ADD is
    Port ( A : in  STD_LOGIC;      -- "in"  = input pin
           B : in  STD_LOGIC;
           S : out STD_LOGIC;      -- "out" = output pin
           R : out STD_LOGIC);     -- no ";" after the last port
end Half_ADD;

-- ARCHITECTURE = the inside of the box: what it does.
architecture Behavioral of Half_ADD is
begin
    -- Truth table:  A B | S R
    --               0 0 | 0 0
    --               0 1 | 1 0
    --               1 0 | 1 0
    --               1 1 | 0 1
    S <= A xor B;   -- "<=" means "this output is connected to this logic"
    R <= A and B;
end Behavioral;
