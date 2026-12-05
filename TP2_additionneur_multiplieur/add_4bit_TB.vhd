-- TP2 Partie 4 : testbench of add_4bit. Exactly rca_4bit_TB, only the component changed.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
library std;
use std.textio.all;

entity add_4bit_TB is
end add_4bit_TB;

architecture Behavioral of add_4bit_TB is

    component add_4bit is
        Port ( A : in  STD_LOGIC_VECTOR (3 downto 0);
               B : in  STD_LOGIC_VECTOR (3 downto 0);
               S : out STD_LOGIC_VECTOR (4 downto 0));
    end component;

    signal A_TB, B_TB : STD_LOGIC_VECTOR (3 downto 0);
    signal S_TB       : STD_LOGIC_VECTOR (4 downto 0);

begin
    DUT : add_4bit port map (A => A_TB, B => B_TB, S => S_TB);

    stimulus : process
        file Finput  : TEXT open READ_MODE  is "input_file_4bit.txt";
        file Foutput : TEXT open WRITE_MODE is "ouput_file_add.txt";
        variable L_in, L_out : line;
        variable va, vb : STD_LOGIC_VECTOR (3 downto 0);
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
            writeline(Foutput, L_out);
        end loop;
        wait;
    end process;

end Behavioral;
