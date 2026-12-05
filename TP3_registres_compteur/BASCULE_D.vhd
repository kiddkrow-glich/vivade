-- TP3 Partie 1 : D flip-flop, sensitive to the RISING edge of CLK.
-- Rule: at each rising edge of CLK, Q takes the value of D. Between edges, Q does not move.
-- This is the first SEQUENTIAL circuit: it has memory.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BASCULE_D is
    Port ( D   : in  STD_LOGIC;
           CLK : in  STD_LOGIC;
           Q   : out STD_LOGIC);
end BASCULE_D;

architecture Behavioral of BASCULE_D is
begin
    -- A PROCESS runs again every time a signal of its "sensitivity list" (CLK) changes.
    -- Inside a process, lines are read from top to bottom, like a program.
    process (CLK)
    begin
        if CLK'event and CLK = '1' then   -- CLK just changed AND is now '1'  => rising edge
            Q <= D;
        end if;
        -- no "else": if it is not a rising edge, Q keeps its value => memory
    end process;
end Behavioral;
