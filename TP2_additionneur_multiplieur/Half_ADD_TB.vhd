-- TP2 Partie 1 : testbench of the half adder (code given in the TP).
-- Reads A and B from a text file, line by line, and prints A, B, S, C in the Tcl console.
-- A testbench is a "virtual lab bench": it has NO ports, it only drives the circuit.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;   -- lets read()/write() work with STD_LOGIC
library std;
use std.textio.all;              -- text files: TEXT, line, readline, writeline...

entity Half_ADD_TB is
--  no Port: a testbench has no pins
end Half_ADD_TB;

architecture Behavioral of Half_ADD_TB is

    -- 1) Declare the circuit we want to test (copy of its entity, with "component")
    component half_add is
        Port ( A : in  STD_LOGIC;
               B : in  STD_LOGIC;
               S : out STD_LOGIC;
               C : out STD_LOGIC);
    end component;

    -- 2) Wires (signals) that we connect to its pins
    signal A_TB : STD_LOGIC;
    signal B_TB : STD_LOGIC;
    signal S_TB : STD_LOGIC;
    signal C_TB : STD_LOGIC;

begin
    -- 3) Place the circuit (DUT = Device Under Test) and connect its pins to our wires
    DUT : half_add Port map (A => A_TB, B => B_TB, S => S_TB, C => C_TB);

    -- 4) The stimulus: read the file and apply each line to the inputs
    stimulus : process
        -- If Vivado says it cannot open the file, write the FULL path here, e.g.
        -- "C:/Users/you/Project_ADD/Project_ADD.sim/input_file_half.txt"  (use / not \)
        file Finput : TEXT open READ_MODE is "input_file_half.txt";
        variable current_read_line   : line;
        variable current_read_field1 : STD_LOGIC;
        variable current_read_field2 : STD_LOGIC;
        variable current_write_line  : line;
    begin
        while (not endfile(Finput)) loop
            readline(Finput, current_read_line);             -- take one line of the file
            read(current_read_line, current_read_field1);    -- first value  -> A
            read(current_read_line, current_read_field2);    -- second value -> B
            A_TB <= current_read_field1;
            B_TB <= current_read_field2;
            wait for 10 ns;                                  -- let the circuit react

            write(current_write_line, string'("A = "));  write(current_write_line, A_TB);
            write(current_write_line, string'(" B = ")); write(current_write_line, B_TB);
            write(current_write_line, string'(" S = ")); write(current_write_line, S_TB);
            write(current_write_line, string'(" C = ")); write(current_write_line, C_TB);
            writeline(OUTPUT, current_write_line);           -- OUTPUT = the Tcl console
        end loop;
        wait;   -- stop here forever (otherwise the process would start again)
    end process;

end Behavioral;
