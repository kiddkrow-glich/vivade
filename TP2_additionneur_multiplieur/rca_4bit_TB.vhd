-- TP2 Partie 3 : testbench of rca_4bit.
-- Reads "A B" (two 4-bit vectors) on each line of input_file_4bit.txt
-- and writes "A B S" on each line of ouput_file.txt.
--
-- Where is ouput_file.txt?  In  <your project>/<project>.sim/sim_1/behav/xsim/

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;   -- needed to read/write STD_LOGIC_VECTOR
library std;
use std.textio.all;

entity rca_4bit_TB is
end rca_4bit_TB;

architecture Behavioral of rca_4bit_TB is

    component rca_4bit is
        generic (N : INTEGER := 4);
        Port ( A : in  STD_LOGIC_VECTOR (N-1 downto 0);
               B : in  STD_LOGIC_VECTOR (N-1 downto 0);
               S : out STD_LOGIC_VECTOR (N   downto 0));
    end component;

    signal A_TB, B_TB : STD_LOGIC_VECTOR (3 downto 0);
    signal S_TB       : STD_LOGIC_VECTOR (4 downto 0);

begin
    DUT : rca_4bit port map (A => A_TB, B => B_TB, S => S_TB);

    stimulus : process
        file Finput  : TEXT open READ_MODE  is "input_file_4bit.txt";
        file Foutput : TEXT open WRITE_MODE is "ouput_file.txt";
        variable L_in, L_out : line;
        variable va, vb : STD_LOGIC_VECTOR (3 downto 0);   -- read() fills exactly 4 bits
    begin
        while (not endfile(Finput)) loop
            readline(Finput, L_in);
            read(L_in, va);
            read(L_in, vb);
            A_TB <= va;
            B_TB <= vb;
            wait for 10 ns;

            write(L_out, string'("A = "));   write(L_out, A_TB);
            write(L_out, string'(" B = "));  write(L_out, B_TB);
            write(L_out, string'(" S = "));  write(L_out, S_TB);
            writeline(Foutput, L_out);       -- this time: to the file, not the console
        end loop;
        wait;
    end process;

end Behavioral;
