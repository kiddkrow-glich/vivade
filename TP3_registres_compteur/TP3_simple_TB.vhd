-- TP3 Parties 1, 2, 3 : one small testbench that tests BASCULE_D, SHIFT_R and SHIFT_L
-- at the same time (they all have the same inputs: a data bit and a clock).
-- Run it, then look at the waveform: D_TB, Q_D, Q_R, Q_L.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TP3_simple_TB is
end TP3_simple_TB;

architecture Behavioral of TP3_simple_TB is

    component BASCULE_D is
        Port ( D : in STD_LOGIC; CLK : in STD_LOGIC; Q : out STD_LOGIC);
    end component;
    component SHIFT_R is
        Port ( DATA : in STD_LOGIC; CLK : in STD_LOGIC; Q : out STD_LOGIC_VECTOR (3 downto 0));
    end component;
    component SHIFT_L is
        Port ( DATA : in STD_LOGIC; CLK : in STD_LOGIC; Q : out STD_LOGIC_VECTOR (3 downto 0));
    end component;

    signal CLK_TB : STD_LOGIC := '0';   -- := '0' gives a START value (otherwise it is 'U')
    signal D_TB   : STD_LOGIC := '0';
    signal Q_D    : STD_LOGIC;
    signal Q_R    : STD_LOGIC_VECTOR (3 downto 0);
    signal Q_L    : STD_LOGIC_VECTOR (3 downto 0);

begin
    U1 : BASCULE_D port map (D => D_TB,    CLK => CLK_TB, Q => Q_D);
    U2 : SHIFT_R   port map (DATA => D_TB, CLK => CLK_TB, Q => Q_R);
    U3 : SHIFT_L   port map (DATA => D_TB, CLK => CLK_TB, Q => Q_L);

    -- clock: period 20 ns (10 ns at '0', 10 ns at '1'), forever
    clk : process
    begin
        wait for 10 ns;              -- wait first: rising edges at 10, 30, 50 ns...
        CLK_TB <= not CLK_TB;        -- ...so they never fall exactly when the data changes
    end process;

    -- data: we send the bits 1, 0, 1, 1, 0, 0, 0, 0 (one per clock period)
    input : process
    begin
        D_TB <= '1'; wait for 20 ns;
        D_TB <= '0'; wait for 20 ns;
        D_TB <= '1'; wait for 20 ns;
        D_TB <= '1'; wait for 20 ns;
        D_TB <= '0'; wait for 20 ns;
        D_TB <= '0'; wait for 20 ns;
        D_TB <= '0'; wait for 20 ns;
        D_TB <= '0';
        wait;
    end process;

end Behavioral;
