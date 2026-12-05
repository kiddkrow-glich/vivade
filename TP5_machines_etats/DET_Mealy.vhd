-- TP5 Partie 1 : "101" sequence detector, MEALY machine (figure 2 of the TP).
--
-- States:  A = nothing received yet
--          B = received "1"
--          C = received "10"
-- Transitions (input / output):
--   A : 0/0 -> A    1/0 -> B
--   B : 1/0 -> B    0/0 -> C
--   C : 0/0 -> A    1/1 -> B      <- "101" found: dout = 1
--
-- MEALY = the output depends on the STATE and on the INPUT (dout = 1 only "in C AND din = 1").
--
-- Written with 3 parts, like in the course:
--   1) sequential process : state register (changes only on the clock edge)
--   2) combinational process : computes the next state
--   3) output : computes dout

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DET_Mealy is
    Port ( din   : in  STD_LOGIC;
           CLK   : in  STD_LOGIC;
           reset : in  STD_LOGIC;    -- '1' = go back to state A
           dout  : out STD_LOGIC);
end DET_Mealy;

architecture Behavioral of DET_Mealy is

    -- We create our OWN type: a signal of type Etat can only be A, B or C.
    type Etat is (A, B, C);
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

    -- 2) Next state (no clock here: it is pure logic)
    Combinatoire_etats : process (din, Etat_present)
    begin
        case Etat_present is
            when A =>
                if din = '1' then Etat_futur <= B;
                else              Etat_futur <= A;
                end if;
            when B =>
                if din = '0' then Etat_futur <= C;
                else              Etat_futur <= B;
                end if;
            when C =>
                if din = '1' then Etat_futur <= B;
                else              Etat_futur <= A;
                end if;
        end case;
    end process Combinatoire_etats;

    -- 3) Output: depends on state AND input -> Mealy
    dout <= '1' when (Etat_present = C and din = '1') else '0';

end Behavioral;
