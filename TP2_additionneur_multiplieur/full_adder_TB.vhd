-- TP2 Partie 2 : testbench of the full adder. Same idea as Half_ADD_TB,
-- but each line of the file has 3 values: A B Cin.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
library std;
use std.textio.all;

entity full_adder_TB is
end full_adder_TB;

architecture Behavioral of full_adder_TB is

    component full_adder is
        Port ( A    : in  STD_LOGIC;
               B    : in  STD_LOGIC;
               Cin  : in  STD_LOGIC;
               S    : out STD_LOGIC;
               Cout : out STD_LOGIC);
    end component;

    signal A_TB, B_TB, Cin_TB, S_TB, Cout_TB : STD_LOGIC;

begin
    DUT : full_adder port map (A => A_TB, B => B_TB, Cin => Cin_TB, S => S_TB, Cout => Cout_TB);

    stimulus : process
        file Finput : TEXT open READ_MODE is "input_file_full.txt";
        variable L_in  : line;
        variable L_out : line;
        variable va, vb, vc : STD_LOGIC;
    begin
        while (not endfile(Finput)) loop
            readline(Finput, L_in);
            read(L_in, va);
            read(L_in, vb);
            read(L_in, vc);
            A_TB <= va;  B_TB <= vb;  Cin_TB <= vc;
            wait for 10 ns;

            write(L_out, string'("A = "));      write(L_out, A_TB);
            write(L_out, string'(" B = "));     write(L_out, B_TB);
            write(L_out, string'(" Cin = "));   write(L_out, Cin_TB);
            write(L_out, string'("  -> S = ")); write(L_out, S_TB);
            write(L_out, string'(" Cout = "));  write(L_out, Cout_TB);
            writeline(OUTPUT, L_out);
        end loop;
        wait;
    end process;

end Behavioral;
