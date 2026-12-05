-- TP4 Partie 1 : small testbench of Dec_2x4 (tries G = 1, then the 4 codes with G = 0).

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity dec_2x4_TB is
end dec_2x4_TB;

architecture Behavioral of dec_2x4_TB is

    component Dec_2x4 is
        Port ( G     : in  STD_LOGIC;
               e_in  : in  STD_LOGIC_VECTOR (1 downto 0);
               s_out : out STD_LOGIC_VECTOR (3 downto 0));
    end component;

    signal G_TB : STD_LOGIC;
    signal e_TB : STD_LOGIC_VECTOR (1 downto 0);
    signal s_TB : STD_LOGIC_VECTOR (3 downto 0);

begin
    DUT : Dec_2x4 port map (G => G_TB, e_in => e_TB, s_out => s_TB);

    process
    begin
        G_TB <= '1'; e_TB <= "10"; wait for 10 ns;   -- disabled: expect 0000
        G_TB <= '0'; e_TB <= "00"; wait for 10 ns;   -- expect 0001
                     e_TB <= "01"; wait for 10 ns;   -- expect 0010
                     e_TB <= "10"; wait for 10 ns;   -- expect 0100
                     e_TB <= "11"; wait for 10 ns;   -- expect 1000
        wait;
    end process;

end Behavioral;
