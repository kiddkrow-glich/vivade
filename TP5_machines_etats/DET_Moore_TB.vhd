-- TP5 Partie 2 : testbench of DET_Moore, with the 3 processes of the TP (clk, reset, din).
--
-- TWO CHANGES compared to the TP sheet, both needed for the simulation to make sense:
--  1) CLK_TB starts at '0'  ( := '0' ). Without it, CLK_TB = 'U' and "not 'U'" = 'U' forever:
--     the clock would never move.
--  2) din changes every clk_period (100 ns) instead of every 10 ns. With 10 ns, din would change
--     10 times during one clock period, and the machine (which only looks at din on the rising
--     edge) would miss most of the bits.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DET_Moore_TB is
end DET_Moore_TB;

architecture Behavioral of DET_Moore_TB is

    component DET_Moore is
        Port ( din   : in  STD_LOGIC;
               CLK   : in  STD_LOGIC;
               reset : in  STD_LOGIC;
               dout  : out STD_LOGIC);
    end component;

    constant clk_period : time := 100 ns;   -- constant = a name for a fixed value

    signal CLK_TB   : STD_LOGIC := '0';
    signal reset_TB : STD_LOGIC := '0';
    signal din_TB   : STD_LOGIC := '0';
    signal dout_TB  : STD_LOGIC;

begin
    DUT : DET_Moore port map (din => din_TB, CLK => CLK_TB, reset => reset_TB, dout => dout_TB);

    -- Process for the CLK signal (from the TP): period = 2 x 50 ns = 100 ns
    clk : process
    begin
        CLK_TB <= not CLK_TB;
        wait for 50 ns;
    end process;

    -- Process for the reset signal (from the TP): reset during the first period
    stim_proc : process
    begin
        reset_TB <= '1';
        wait for clk_period;
        reset_TB <= '0';
        wait;
    end process;

    -- Process for din (from the TP). Input sequence: 0010101101
    -- CLK_TB rises at t = 0, 100, 200 ns... The first "wait for 25 ns" shifts din so that it
    -- changes BETWEEN two rising edges, never exactly on one (easier to read on the waveform).
    input : process
    begin
        wait for 25 ns;
        din_TB <= '0'; wait for clk_period;
        din_TB <= '0'; wait for clk_period;
        din_TB <= '1'; wait for clk_period;
        din_TB <= '0'; wait for clk_period;
        din_TB <= '1'; wait for clk_period;   -- "101" -> dout = 1 during the NEXT clock period (Moore is 1 clock late)
        din_TB <= '0'; wait for clk_period;
        din_TB <= '1'; wait for clk_period;   -- "101" again (overlapping) -> dout = 1 one period later
        din_TB <= '1'; wait for clk_period;
        din_TB <= '0'; wait for clk_period;
        din_TB <= '1'; wait for clk_period;   -- "101" -> dout = 1 one period later
        wait;
    end process;

end Behavioral;
