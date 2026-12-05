-- TP4 Partie 2 : testbench of Dec_3x8. Each line of input.txt = "G e_in" (e.g. "0 110").
-- Results written in output.txt (in <project>.sim/sim_1/behav/xsim/).

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
library std;
use std.textio.all;

entity dec_3x8_TB is
end dec_3x8_TB;

architecture Behavioral of dec_3x8_TB is

    component Dec_3x8 is
        Port ( G     : in  STD_LOGIC;
               e_in  : in  STD_LOGIC_VECTOR (2 downto 0);
               s_out : out STD_LOGIC_VECTOR (7 downto 0));
    end component;

    signal G_TB : STD_LOGIC;
    signal e_TB : STD_LOGIC_VECTOR (2 downto 0);
    signal s_TB : STD_LOGIC_VECTOR (7 downto 0);

begin
    dec_3_8 : Dec_3x8 port map (G => G_TB, e_in => e_TB, s_out => s_TB);

    stimulus : process
        file Finput  : TEXT open READ_MODE  is "input.txt";
        file Foutput : TEXT open WRITE_MODE is "output.txt";
        variable L_in, L_out : line;
        variable vG : STD_LOGIC;
        variable ve : STD_LOGIC_VECTOR (2 downto 0);
    begin
        while (not endfile(Finput)) loop
            readline(Finput, L_in);
            read(L_in, vG);
            read(L_in, ve);
            G_TB <= vG;
            e_TB <= ve;
            wait for 10 ns;

            write(L_out, string'("G = "));          write(L_out, G_TB);
            write(L_out, string'("  e_in = "));     write(L_out, e_TB);
            write(L_out, string'("  s_out = "));    write(L_out, s_TB);
            writeline(Foutput, L_out);
        end loop;
        wait;
    end process;

end Behavioral;
