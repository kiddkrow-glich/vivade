-- TP6 Partie 2 : testbench of LFSR (and of LFSR_max, side by side, same CLK and START).
--
-- START_TB = '0' at the beginning  -> loads "11111110"
-- START_TB = '1' after             -> the LFSRs run
-- (Careful, as the TP says: if START stayed '0', the LFSR would stay frozen on "11111110".)
--
-- At each rising edge the testbench writes the states in output_file.txt, and writes a line
-- each time a register comes back to "11111110": that number of clocks = number of
-- different pseudo-random values (the period).
-- Simulation time: more than 256 x 10 ns, so run at least 3000 ns (Run for 3000 ns, or
-- change "1000 ns" to "3000 ns" in Settings > Simulation > xsim.simulate.runtime).

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
library std;
use std.textio.all;

entity LFSR_TB is
end LFSR_TB;

architecture Behavioral of LFSR_TB is

    component LFSR is
        Port ( CLK : in STD_LOGIC; START : in STD_LOGIC; S : out STD_LOGIC_VECTOR (7 downto 0));
    end component;
    component LFSR_max is
        Port ( CLK : in STD_LOGIC; START : in STD_LOGIC; S : out STD_LOGIC_VECTOR (7 downto 0));
    end component;

    signal CLK_TB   : STD_LOGIC := '0';
    signal START_TB : STD_LOGIC := '0';
    signal S_TB     : STD_LOGIC_VECTOR (7 downto 0);
    signal Smax_TB  : STD_LOGIC_VECTOR (7 downto 0);

begin
    DUT  : LFSR     port map (CLK => CLK_TB, START => START_TB, S => S_TB);
    DUT2 : LFSR_max port map (CLK => CLK_TB, START => START_TB, S => Smax_TB);

    -- clock: period 10 ns
    clk : process
    begin
        wait for 5 ns;
        CLK_TB <= not CLK_TB;
    end process;

    -- START: '0' for 22 ns (load the initial value), then '1' forever
    start : process
    begin
        START_TB <= '0';
        wait for 22 ns;
        START_TB <= '1';
        wait;
    end process;

    -- write the states and find the periods
    observe : process
        file Foutput : TEXT open WRITE_MODE is "output_file.txt";
        variable L : line;
        variable n : integer := 0;      -- number of clock edges since START = '1'
    begin
        wait until START_TB = '1';
        loop
            wait until CLK_TB'event and CLK_TB = '1';
            wait for 1 ns;
            n := n + 1;
            write(L, n);  write(L, string'("  LFSR = "));  write(L, S_TB);
            write(L, string'("  LFSR_max = "));            write(L, Smax_TB);
            writeline(Foutput, L);
            if S_TB = "11111110" then
                write(L, string'("LFSR back to 11111110 after "));     write(L, n);
                write(L, string'(" clocks"));  writeline(OUTPUT, L);
            end if;
            if Smax_TB = "11111110" then
                write(L, string'("LFSR_max back to 11111110 after ")); write(L, n);
                write(L, string'(" clocks"));  writeline(OUTPUT, L);
            end if;
        end loop;
    end process;

end Behavioral;
