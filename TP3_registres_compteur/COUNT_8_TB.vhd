-- TP3 Partie 5 : testbench of COUNT_8. Look at Q_TB in the waveform
-- (right-click Q_TB > Radix > Unsigned Decimal): 0 1 2 3 4 5 6 7 0 1 ...

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity COUNT_8_TB is
end COUNT_8_TB;

architecture Behavioral of COUNT_8_TB is

    component COUNT_8 is
        Port ( CLK   : in  STD_LOGIC;
               RESET : in  STD_LOGIC;
               Q     : out STD_LOGIC_VECTOR (2 downto 0));
    end component;

    signal CLK_TB   : STD_LOGIC := '0';
    signal RESET_TB : STD_LOGIC := '1';
    signal Q_TB     : STD_LOGIC_VECTOR (2 downto 0);

begin
    DUT : COUNT_8 port map (CLK => CLK_TB, RESET => RESET_TB, Q => Q_TB);

    clk : process
    begin
        wait for 10 ns;              -- wait first: rising edges at 10, 30, 50 ns...
        CLK_TB <= not CLK_TB;        -- ...so they never fall exactly when the data changes
    end process;

    rst : process
    begin
        RESET_TB <= '1'; wait for 25 ns;    -- reset at the start
        RESET_TB <= '0'; wait for 300 ns;   -- count (15 rising edges)
        RESET_TB <= '1'; wait for 20 ns;    -- reset in the middle: back to 0
        RESET_TB <= '0';
        wait;
    end process;

end Behavioral;
