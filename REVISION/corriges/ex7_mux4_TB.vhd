-- Exercice 7 : testbench du mux4 (exercice 2). On fixe E = "1010" et on essaie les 4 SEL.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mux4_TB is
end mux4_TB;

architecture Behavioral of mux4_TB is
    component mux4 is
        Port ( E : in STD_LOGIC_VECTOR (3 downto 0); SEL : in STD_LOGIC_VECTOR (1 downto 0); Y : out STD_LOGIC);
    end component;
    signal E_TB   : STD_LOGIC_VECTOR (3 downto 0) := "1010";
    signal SEL_TB : STD_LOGIC_VECTOR (1 downto 0);
    signal Y_TB   : STD_LOGIC;
begin
    DUT : mux4 port map (E => E_TB, SEL => SEL_TB, Y => Y_TB);

    process
    begin
        SEL_TB <= "00"; wait for 10 ns;   -- Y = E(0) = 0
        SEL_TB <= "01"; wait for 10 ns;   -- Y = E(1) = 1
        SEL_TB <= "10"; wait for 10 ns;   -- Y = E(2) = 0
        SEL_TB <= "11"; wait for 10 ns;   -- Y = E(3) = 1
        wait;
    end process;
end Behavioral;
