-- TP3 Partie 5 (part a) : JK flip-flop, rising edge, with asynchronous reset (active '1').
--
--   J K | Q after the rising edge
--   0 0 | Q        (keep)
--   0 1 | 0        (reset)
--   1 0 | 1        (set)
--   1 1 | not Q    (toggle)  <- this is the case used by the counter

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BASCULE_JK is
    Port ( J     : in  STD_LOGIC;
           K     : in  STD_LOGIC;
           CLK   : in  STD_LOGIC;
           RESET : in  STD_LOGIC;
           Q     : out STD_LOGIC;
           Qn    : out STD_LOGIC);   -- Qn = not Q
end BASCULE_JK;

architecture Behavioral of BASCULE_JK is
    signal Qint : STD_LOGIC;   -- internal Q, because the toggle case must READ Q
begin
    process (CLK, RESET)
    begin
        if RESET = '1' then
            Qint <= '0';
        elsif CLK'event and CLK = '1' then
            if    J = '0' and K = '0' then Qint <= Qint;
            elsif J = '0' and K = '1' then Qint <= '0';
            elsif J = '1' and K = '0' then Qint <= '1';
            else                           Qint <= not Qint;
            end if;
        end if;
    end process;

    Q  <= Qint;
    Qn <= not Qint;
end Behavioral;
