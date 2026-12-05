-- TP6 Partie 2, question 2 : LFSR with the MAXIMUM number of values (2^8 - 1 = 255).
--
-- 1 + x^3 + x^8 only gives 217 different values before repeating, because this polynomial
-- is not "primitive". Matlab's primpoly(8) gives the primitive polynomial
--        P(x) = 1 + x^2 + x^3 + x^4 + x^8        (D^8+D^4+D^3+D^2+1)
-- Rule used in our wiring: the term x^k means "take the output of flip-flop k-1".
--   x^3 + x^8          ->  S2 xor S7                      (LFSR.vhd)
--   x^2 + x^3 + x^4 + x^8 -> S1 xor S2 xor S3 xor S7       (this file)
-- EVERYTHING ELSE IS IDENTICAL to LFSR.vhd: only the feedback line changes.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity LFSR_max is
    Port ( CLK   : in  STD_LOGIC;
           START : in  STD_LOGIC;
           S     : out STD_LOGIC_VECTOR (7 downto 0));
end LFSR_max;

architecture Structural of LFSR_max is

    component DFF_RS is
        Port ( D     : in  STD_LOGIC;
               Set   : in  STD_LOGIC;
               Reset : in  STD_LOGIC;
               CLK   : in  STD_LOGIC;
               Q     : out STD_LOGIC;
               Qn    : out STD_LOGIC);
    end component;

    signal etat, d_in, set_n, reset_n : STD_LOGIC_VECTOR (7 downto 0);

begin
    set_n(0)   <= '1';
    reset_n(0) <= START;
    set_n(7 downto 1)   <= (others => START);
    reset_n(7 downto 1) <= "1111111";

    d_in(0)          <= etat(1) xor etat(2) xor etat(3) xor etat(7);   -- <- the only change
    d_in(7 downto 1) <= etat(6 downto 0);

    ffs : for i in 0 to 7 generate
        FF : DFF_RS port map (D => d_in(i), Set => set_n(i), Reset => reset_n(i),
                              CLK => CLK, Q => etat(i), Qn => open);
    end generate;

    S <= etat;
end Structural;
