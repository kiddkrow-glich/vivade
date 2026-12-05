-- TP2 Partie 4 : testbench of mult_2bit. Reads "A B" (2 bits each), writes "A B P".

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
library std;
use std.textio.all;

entity mult_2bit_TB is
end mult_2bit_TB;

architecture Behavioral of mult_2bit_TB is

    component mult_2bit is
        Port ( A : in  STD_LOGIC_VECTOR (1 downto 0);
               B : in  STD_LOGIC_VECTOR (1 downto 0);
               P : out STD_LOGIC_VECTOR (3 downto 0));
    end component;

    signal A_TB, B_TB : STD_LOGIC_VECTOR (1 downto 0);
    signal P_TB       : STD_LOGIC_VECTOR (3 downto 0);

begin
    DUT : mult_2bit port map (A => A_TB, B => B_TB, P => P_TB);

    stimulus : process
        file Finput  : TEXT open READ_MODE  is "input_file_mult.txt";
        file Foutput : TEXT open WRITE_MODE is "ouput_file_mult.txt";
        variable L_in, L_out : line;
        variable va, vb : STD_LOGIC_VECTOR (1 downto 0);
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
            write(L_out, string'(" P = "));  write(L_out, P_TB);
            writeline(Foutput, L_out);
        end loop;
        wait;
    end process;

end Behavioral;
