-- TP4 Partie 1 : decoder 2 -> 4 with enable G (G is ACTIVE LOW: G = '1' turns everything off).
--
--   G e_in | s_out
--   1  xx  | 0000
--   0  00  | 0001
--   0  01  | 0010
--   0  10  | 0100
--   0  11  | 1000
--
-- "Decoder" = the binary number on e_in chooses WHICH ONE output goes to '1'.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Dec_2x4 is
    Port ( G     : in  STD_LOGIC;
           e_in  : in  STD_LOGIC_VECTOR (1 downto 0);
           s_out : out STD_LOGIC_VECTOR (3 downto 0));
end Dec_2x4;

architecture Behavioral of Dec_2x4 is
begin
    -- G and e_in are read inside the process -> they must be in the sensitivity list.
    process (G, e_in)
    begin
        if G = '1' then
            s_out <= "0000";
        else
            case e_in is                       -- "case" = choose according to the value
                when "00"   => s_out <= "0001";
                when "01"   => s_out <= "0010";
                when "10"   => s_out <= "0100";
                when "11"   => s_out <= "1000";
                when others => s_out <= "0000"; -- mandatory: covers 'U', 'X', 'Z'... values
            end case;
        end if;
    end process;
end Behavioral;
