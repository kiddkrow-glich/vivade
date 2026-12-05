-- TP4 Partie 2 : decoder 3 -> 8 built from ONE Dec_2x4 + 8 AND gates (logigramme of the TP).
--
-- Idea: the Dec_2x4 decodes the 2 low bits e_in(1..0) -> one of y(3..0) is '1'.
--       The high bit e_in(2) chooses the half:
--         e_in(2) = '0' -> s_out(3..0) = y   and  s_out(7..4) = 0000
--         e_in(2) = '1' -> s_out(7..4) = y   and  s_out(3..0) = 0000
-- G (active low) goes straight to the Dec_2x4: if G = '1', y = 0000 so all outputs are 0.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Dec_3x8 is
    Port ( G     : in  STD_LOGIC;
           e_in  : in  STD_LOGIC_VECTOR (2 downto 0);
           s_out : out STD_LOGIC_VECTOR (7 downto 0));
end Dec_3x8;

architecture Structural of Dec_3x8 is

    component Dec_2x4 is
        Port ( G     : in  STD_LOGIC;
               e_in  : in  STD_LOGIC_VECTOR (1 downto 0);
               s_out : out STD_LOGIC_VECTOR (3 downto 0));
    end component;

    signal y : STD_LOGIC_VECTOR (3 downto 0);   -- outputs of the Dec_2x4

begin
    -- e_in(1 downto 0) = a "slice" of the bus: only bits 1 and 0
    DEC : Dec_2x4 port map (G => G, e_in => e_in(1 downto 0), s_out => y);

    -- lower half: active when e_in(2) = '0'
    s_out(0) <= y(0) and not e_in(2);
    s_out(1) <= y(1) and not e_in(2);
    s_out(2) <= y(2) and not e_in(2);
    s_out(3) <= y(3) and not e_in(2);
    -- upper half: active when e_in(2) = '1'
    s_out(4) <= y(0) and e_in(2);
    s_out(5) <= y(1) and e_in(2);
    s_out(6) <= y(2) and e_in(2);
    s_out(7) <= y(3) and e_in(2);
end Structural;
