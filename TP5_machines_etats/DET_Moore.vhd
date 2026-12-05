-- TP5 Partie 2 : "101" sequence detector, MOORE machine (figure 3 of the TP).
--
-- States (output written in the state):
--   A/Z=0 : nothing      0 -> A   1 -> B
--   B/Z=0 : got "1"      1 -> B   0 -> C
--   C/Z=0 : got "10"     1 -> D   0 -> A
--   D/Z=1 : got "101"    1 -> B   0 -> C     <- dout = 1 while we are in D
--
-- MOORE = the output depends ONLY on the state. It needs one more state than Mealy (D),
-- and dout appears one clock later, but it is stable for a whole clock period.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DET_Moore is
    Port ( din   : in  STD_LOGIC;
           CLK   : in  STD_LOGIC;
           reset : in  STD_LOGIC;
           dout  : out STD_LOGIC);
end DET_Moore;

architecture Behavioral of DET_Moore is

    type Etat is (A, B, C, D);
    signal Etat_present, Etat_futur : Etat := A;

begin

    -- 1) State register
    Sequentiel_maj_etat : process (CLK, reset)
    begin
        if reset = '1' then
            Etat_present <= A;
        elsif CLK'event and CLK = '1' then
            Etat_present <= Etat_futur;
        end if;
    end process Sequentiel_maj_etat;

    -- 2) Next state
    Combinatoire_etats : process (din, Etat_present)
    begin
        case Etat_present is
            when A =>
                if din = '1' then Etat_futur <= B; else Etat_futur <= A; end if;
            when B =>
                if din = '1' then Etat_futur <= B; else Etat_futur <= C; end if;
            when C =>
                if din = '1' then Etat_futur <= D; else Etat_futur <= A; end if;
            when D =>
                if din = '1' then Etat_futur <= B; else Etat_futur <= C; end if;
        end case;
    end process Combinatoire_etats;

    -- 3) Output: depends ONLY on the state -> Moore
    dout <= '1' when Etat_present = D else '0';

end Behavioral;
