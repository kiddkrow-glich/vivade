-- TP6 Partie 1 : D flip-flop with SYNCHRONOUS reset RAZ ("Remise A Zero"), active LOW.
-- Synchronous = the reset is only taken into account ON THE CLOCK EDGE.
--   rising edge of CLK:  if RAZ = '0' then Q <= '0'  else Q <= D

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DFF_RAZ is
    Port ( D   : in  STD_LOGIC;
           CLK : in  STD_LOGIC;
           RAZ : in  STD_LOGIC;
           Q   : out STD_LOGIC;
           Qn  : out STD_LOGIC);
end DFF_RAZ;

architecture Behavioral of DFF_RAZ is
    signal Qint : STD_LOGIC := '0';
begin
    -- Only CLK in the sensitivity list: RAZ alone cannot wake the process up -> synchronous.
    process (CLK)
    begin
        if CLK'event and CLK = '1' then
            if RAZ = '0' then
                Qint <= '0';
            else
                Qint <= D;
            end if;
        end if;
    end process;

    Q  <= Qint;
    Qn <= not Qint;
end Behavioral;
