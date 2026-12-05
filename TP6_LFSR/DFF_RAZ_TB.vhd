-- TP6 Partie 1 : small testbench of DFF_RAZ.
-- Look at the waveform: when RAZ goes to '0', Q goes to '0' only at the NEXT rising edge.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DFF_RAZ_TB is
end DFF_RAZ_TB;

architecture Behavioral of DFF_RAZ_TB is

    component DFF_RAZ is
        Port ( D, CLK, RAZ : in STD_LOGIC; Q, Qn : out STD_LOGIC);
    end component;

    signal CLK_TB : STD_LOGIC := '0';
    signal D_TB   : STD_LOGIC := '0';
    signal RAZ_TB : STD_LOGIC := '1';
    signal Q_TB, Qn_TB : STD_LOGIC;

begin
    DUT : DFF_RAZ port map (D => D_TB, CLK => CLK_TB, RAZ => RAZ_TB, Q => Q_TB, Qn => Qn_TB);

    clk : process
    begin
        CLK_TB <= not CLK_TB;
        wait for 50 ns;          -- period 100 ns, rising edges at 0, 100, 200 ns...
    end process;

    input : process
    begin
        D_TB <= '0'; wait for 160 ns;
        D_TB <= '1'; wait for 200 ns;   -- Q becomes 1 at the edge t = 200 ns
        RAZ_TB <= '0'; wait for 230 ns; -- RAZ at 360 ns, but Q falls only at the edge t = 400 ns
        RAZ_TB <= '1';                  -- Q comes back to D = 1 at the next edge
        wait;
    end process;

end Behavioral;
