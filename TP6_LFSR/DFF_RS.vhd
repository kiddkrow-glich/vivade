-- TP6 Partie 1 : D flip-flop with ASYNCHRONOUS Set and Reset, both active LOW.
-- Asynchronous = they act immediately, without waiting for the clock.
--   Reset = '0'  -> Q = '0'   (has priority)
--   Set   = '0'  -> Q = '1'
--   both  = '1'  -> normal D flip-flop on the rising edge of CLK
-- (The entity is called DFF_RS in the TP sheet, even if the text says "DFF_SR".)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DFF_RS is
    Port ( D     : in  STD_LOGIC;
           Set   : in  STD_LOGIC;
           Reset : in  STD_LOGIC;
           CLK   : in  STD_LOGIC;
           Q     : out STD_LOGIC;
           Qn    : out STD_LOGIC);
end DFF_RS;

architecture Behavioral of DFF_RS is
    signal Qint : STD_LOGIC := '0';
begin
    -- Set and Reset ARE in the sensitivity list -> they act at once -> asynchronous.
    process (CLK, Set, Reset)
    begin
        if Reset = '0' then
            Qint <= '0';
        elsif Set = '0' then
            Qint <= '1';
        elsif CLK'event and CLK = '1' then
            Qint <= D;
        end if;
    end process;

    Q  <= Qint;
    Qn <= not Qint;
end Behavioral;
