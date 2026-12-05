-- Exercice 5 : compteur SYNCHRONE 0 -> 9 -> 0 (modulo 10) avec numeric_std.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity compteur10 is
    Port ( CLK, RST : in  STD_LOGIC;
           Q        : out STD_LOGIC_VECTOR (3 downto 0));
end compteur10;

architecture Behavioral of compteur10 is
    signal cnt : unsigned (3 downto 0);   -- signal interne (on doit le LIRE)
begin
    process (CLK, RST)
    begin
        if RST = '1' then
            cnt <= "0000";
        elsif CLK'event and CLK = '1' then
            if cnt = 9 then
                cnt <= "0000";
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;
    Q <= std_logic_vector(cnt);
end Behavioral;
