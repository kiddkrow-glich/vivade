-- TP6 Partie 1 : testbench of DFF_RS with the 4 processes given in the TP.
-- Only change: the signals start at a known value (:= '0' / '1'), otherwise CLK_TB stays 'U'.
-- Each process restarts from its top when it reaches "end process" -> the patterns repeat.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DFF_RS_TB is
end DFF_RS_TB;

architecture Behavioral of DFF_RS_TB is

    component DFF_RS is
        Port ( D     : in  STD_LOGIC;
               Set   : in  STD_LOGIC;
               Reset : in  STD_LOGIC;
               CLK   : in  STD_LOGIC;
               Q     : out STD_LOGIC;
               Qn    : out STD_LOGIC);
    end component;

    signal CLK_TB   : STD_LOGIC := '0';
    signal D_TB     : STD_LOGIC := '0';
    signal Set_TB   : STD_LOGIC := '1';
    signal Reset_TB : STD_LOGIC := '1';
    signal Q_TB, Qn_TB : STD_LOGIC;

begin
    DUT : DFF_RS port map (D => D_TB, Set => Set_TB, Reset => Reset_TB, CLK => CLK_TB,
                           Q => Q_TB, Qn => Qn_TB);

    clk : process
    begin
        CLK_TB <= not CLK_TB;
        wait for 50 ns;
    end process;

    sett : process
    begin
        Set_TB <= '1'; wait for 250 ns;
        Set_TB <= '0'; wait for 270 ns;
        Set_TB <= '1'; wait for 480 ns;
    end process;

    resett : process
    begin
        Reset_TB <= '1'; wait for 40 ns;
        Reset_TB <= '0'; wait for 180 ns;
        Reset_TB <= '1'; wait for 780 ns;
    end process;

    input : process
    begin
        D_TB <= '0'; wait for 60 ns;
        D_TB <= '1'; wait for 370 ns;
        D_TB <= '0'; wait for 230 ns;
        D_TB <= '1'; wait for 340 ns;
    end process;

end Behavioral;
