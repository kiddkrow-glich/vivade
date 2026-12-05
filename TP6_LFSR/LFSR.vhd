-- TP6 Partie 2 : 8-bit LFSR (Linear Feedback Shift Register), polynomial P(x) = 1 + x^3 + x^8
-- (figure 2 of the TP), built with 8 DFF_RS flip-flops.
--
--      +------------------ XOR <---------------------- S2 and S7
--      |
--      +-> [FF0] -> [FF1] -> [FF2] -> [FF3] -> ... -> [FF7]
--           S0       S1       S2       S3              S7
--
-- At each rising edge: every bit moves one place (S0 -> S1 -> ... -> S7)
-- and the new S0 = S2 xor S7.
--
-- START (the Set/Reset inputs of the flip-flops are active LOW):
--   START = '0' : FF0 -> Set = '1', Reset = '0'  => S0 = 0
--                 FF1..FF7 -> Set = '0', Reset = '1' => S1..S7 = 1
--                 => initial state S7..S0 = "11111110"  (never "00000000", which would block:
--                    0 xor 0 = 0 forever)
--   START = '1' : all Set/Reset = '1' => the LFSR runs freely.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity LFSR is
    Port ( CLK   : in  STD_LOGIC;
           START : in  STD_LOGIC;
           S     : out STD_LOGIC_VECTOR (7 downto 0));
end LFSR;

architecture Structural of LFSR is

    component DFF_RS is
        Port ( D     : in  STD_LOGIC;
               Set   : in  STD_LOGIC;
               Reset : in  STD_LOGIC;
               CLK   : in  STD_LOGIC;
               Q     : out STD_LOGIC;
               Qn    : out STD_LOGIC);
    end component;

    -- intermediate signals (as asked in the TP)
    signal etat    : STD_LOGIC_VECTOR (7 downto 0);   -- current state = outputs Q of the FFs
    signal d_in    : STD_LOGIC_VECTOR (7 downto 0);   -- inputs D of the FFs
    signal set_n   : STD_LOGIC_VECTOR (7 downto 0);   -- Set of each FF
    signal reset_n : STD_LOGIC_VECTOR (7 downto 0);   -- Reset of each FF

begin
    -- Set / Reset of each flip-flop, controlled by START
    set_n(0)   <= '1';
    reset_n(0) <= START;
    set_n(7 downto 1)   <= (others => START);   -- (others => START) = "all the bits = START"
    reset_n(7 downto 1) <= "1111111";

    -- D inputs: feedback for FF0, shift for the others
    d_in(0)          <= etat(2) xor etat(7);
    d_in(7 downto 1) <= etat(6 downto 0);        -- FFi receives the output of FF(i-1)

    -- the 8 flip-flops, made with "generate" (same block copied 8 times)
    ffs : for i in 0 to 7 generate
        FF : DFF_RS port map (D     => d_in(i),
                              Set   => set_n(i),
                              Reset => reset_n(i),
                              CLK   => CLK,
                              Q     => etat(i),
                              Qn    => open);    -- open = this output is not used
    end generate;

    S <= etat;
end Structural;
