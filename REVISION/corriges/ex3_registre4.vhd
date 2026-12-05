-- Exercice 3 : registre 4 bits, reset asynchrone (actif a '1') et enable EN.
-- Sur front montant : si EN = '1' alors Q prend D, sinon Q garde sa valeur.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity registre4 is
    Port ( CLK, RST, EN : in  STD_LOGIC;
           D            : in  STD_LOGIC_VECTOR (3 downto 0);
           Q            : out STD_LOGIC_VECTOR (3 downto 0));
end registre4;

architecture Behavioral of registre4 is
begin
    process (CLK, RST)
    begin
        if RST = '1' then
            Q <= "0000";
        elsif CLK'event and CLK = '1' then
            if EN = '1' then
                Q <= D;
            end if;             -- pas de else : Q garde sa valeur
        end if;
    end process;
end Behavioral;
