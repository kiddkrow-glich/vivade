-- Exercice 6 : detecteur de la sequence "110", machine de MOORE.
--   A : rien        1 -> B   0 -> A
--   B : "1"         1 -> C   0 -> A
--   C : "11"        1 -> C   0 -> D
--   D : "110" (Z=1) 1 -> B   0 -> A
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity det110 is
    Port ( din, CLK, reset : in  STD_LOGIC;
           dout            : out STD_LOGIC);
end det110;

architecture Behavioral of det110 is
    type Etat is (A, B, C, D);
    signal Etat_present, Etat_futur : Etat := A;
begin
    -- 1) registre d'etat
    process (CLK, reset)
    begin
        if reset = '1' then
            Etat_present <= A;
        elsif CLK'event and CLK = '1' then
            Etat_present <= Etat_futur;
        end if;
    end process;

    -- 2) etat futur
    process (din, Etat_present)
    begin
        case Etat_present is
            when A => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
            when B => if din = '1' then Etat_futur <= C; else Etat_futur <= A; end if;
            when C => if din = '1' then Etat_futur <= C; else Etat_futur <= D; end if;
            when D => if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
        end case;
    end process;

    -- 3) sortie (Moore : depend seulement de l'etat)
    dout <= '1' when Etat_present = D else '0';
end Behavioral;
