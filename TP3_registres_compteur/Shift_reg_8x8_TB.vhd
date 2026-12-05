-- TP3 Partie 4 : testbench of Shift_reg_8x8.
-- Reads one 8-bit value per line from input_file.txt, gives it to Din, waits one clock,
-- then writes Din and the 4 outputs in output_file.txt.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
library std;
use std.textio.all;

entity Shift_reg_8x8_TB is
end Shift_reg_8x8_TB;

architecture Behavioral of Shift_reg_8x8_TB is

    component Shift_reg_8x8 is
        Port ( CLK   : in  STD_LOGIC;
               Reset : in  STD_LOGIC;
               Din   : in  STD_LOGIC_VECTOR (7 downto 0);
               Dout0 : out STD_LOGIC_VECTOR (7 downto 0);
               Dout1 : out STD_LOGIC_VECTOR (7 downto 0);
               Dout2 : out STD_LOGIC_VECTOR (7 downto 0);
               Dout3 : out STD_LOGIC_VECTOR (7 downto 0));
    end component;

    signal CLK_TB   : STD_LOGIC := '0';
    signal Reset_TB : STD_LOGIC := '1';                       -- start in reset
    signal Din_TB   : STD_LOGIC_VECTOR (7 downto 0) := "00000000";
    signal D0, D1, D2, D3 : STD_LOGIC_VECTOR (7 downto 0);

begin
    DUT : Shift_reg_8x8 port map (CLK => CLK_TB, Reset => Reset_TB, Din => Din_TB,
                                  Dout0 => D0, Dout1 => D1, Dout2 => D2, Dout3 => D3);

    -- clock: period 20 ns
    clk : process
    begin
        wait for 10 ns;              -- wait first: rising edges at 10, 30, 50 ns...
        CLK_TB <= not CLK_TB;        -- ...so they never fall exactly when the data changes
    end process;

    stimulus : process
        file Finput  : TEXT open READ_MODE  is "input_file.txt";
        file Foutput : TEXT open WRITE_MODE is "output_file.txt";
        variable L_in, L_out : line;
        variable v : STD_LOGIC_VECTOR (7 downto 0);
    begin
        wait for 25 ns;          -- stay in reset a little
        Reset_TB <= '0';         -- release reset

        while (not endfile(Finput)) loop
            readline(Finput, L_in);
            read(L_in, v);
            Din_TB <= v;
            wait until CLK_TB'event and CLK_TB = '1';   -- wait for the next rising edge
            wait for 1 ns;                              -- let the outputs update

            write(L_out, string'("Din="));     write(L_out, Din_TB);
            write(L_out, string'("  Dout0=")); write(L_out, D0);
            write(L_out, string'("  Dout1=")); write(L_out, D1);
            write(L_out, string'("  Dout2=")); write(L_out, D2);
            write(L_out, string'("  Dout3=")); write(L_out, D3);
            writeline(Foutput, L_out);
        end loop;

        Reset_TB <= '1';         -- finally, test the reset: everything must go to 0
        wait for 5 ns;
        write(L_out, string'("after Reset: Dout0=")); write(L_out, D0);
        write(L_out, string'("  Dout3="));            write(L_out, D3);
        writeline(Foutput, L_out);
        wait;
    end process;

end Behavioral;
