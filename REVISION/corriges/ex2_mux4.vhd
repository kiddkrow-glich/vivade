-- Exercice 2 : multiplexeur 4 vers 1. SEL choisit quelle entree passe sur Y.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mux4 is
    Port ( E   : in  STD_LOGIC_VECTOR (3 downto 0);
           SEL : in  STD_LOGIC_VECTOR (1 downto 0);
           Y   : out STD_LOGIC);
end mux4;

architecture Behavioral of mux4 is
begin
    process (E, SEL)            -- tout ce qu'on LIT
    begin
        case SEL is
            when "00"   => Y <= E(0);
            when "01"   => Y <= E(1);
            when "10"   => Y <= E(2);
            when "11"   => Y <= E(3);
            when others => Y <= '0';
        end case;
    end process;
end Behavioral;
