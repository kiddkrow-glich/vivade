-- TP3 Partie 4 : shift register with 8-bit input and 4 parallel 8-bit outputs (figure 1).
--
--   Din -8-> [REG] -8-> [REG] -8-> [REG] -8-> [REG]
--             Dout0      Dout1      Dout2      Dout3
--
-- Each REG is like a D flip-flop but 8 bits wide.
-- Reset is ASYNCHRONOUS: when Reset = '1', all outputs go to 0 immediately, without waiting for CLK.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Shift_reg_8x8 is
    Port ( CLK   : in  STD_LOGIC;
           Reset : in  STD_LOGIC;
           Din   : in  STD_LOGIC_VECTOR (7 downto 0);
           Dout0 : out STD_LOGIC_VECTOR (7 downto 0);
           Dout1 : out STD_LOGIC_VECTOR (7 downto 0);
           Dout2 : out STD_LOGIC_VECTOR (7 downto 0);
           Dout3 : out STD_LOGIC_VECTOR (7 downto 0));
end Shift_reg_8x8;

architecture Behavioral of Shift_reg_8x8 is
    -- internal registers (we can't read "out" ports, so we work on signals)
    signal R0, R1, R2, R3 : STD_LOGIC_VECTOR (7 downto 0);
begin

    -- Reset is in the sensitivity list too, because it must act even without a clock edge.
    process (CLK, Reset)
    begin
        if Reset = '1' then                    -- 1st priority: reset (asynchronous)
            R0 <= "00000000";
            R1 <= "00000000";
            R2 <= "00000000";
            R3 <= "00000000";
        elsif CLK'event and CLK = '1' then     -- otherwise, on a rising edge: shift
            R0 <= Din;
            R1 <= R0;
            R2 <= R1;
            R3 <= R2;
            -- IMPORTANT: inside a process, a signal gets its new value only at the END.
            -- So "R1 <= R0" takes the OLD R0, which is exactly what a shift register does.
        end if;
    end process;

    Dout0 <= R0;
    Dout1 <= R1;
    Dout2 <= R2;
    Dout3 <= R3;

end Behavioral;
