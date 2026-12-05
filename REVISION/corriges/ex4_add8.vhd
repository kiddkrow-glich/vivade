-- Exercice 4 : additionneur 8 bits construit avec 8 full_adder (structurel + generate).
-- (necessite full_adder.vhd et Half_ADD.vhd du TP2)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity add8 is
    Port ( A, B : in  STD_LOGIC_VECTOR (7 downto 0);
           S    : out STD_LOGIC_VECTOR (8 downto 0));
end add8;

architecture Structural of add8 is
    component full_adder is
        Port ( A, B, Cin : in STD_LOGIC; S, Cout : out STD_LOGIC);
    end component;
    signal C : STD_LOGIC_VECTOR (8 downto 0);
begin
    C(0) <= '0';
    etages : for i in 0 to 7 generate
        FA : full_adder port map (A => A(i), B => B(i), Cin => C(i), S => S(i), Cout => C(i+1));
    end generate;
    S(8) <= C(8);
end Structural;
