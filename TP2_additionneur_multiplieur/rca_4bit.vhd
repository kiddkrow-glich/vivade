-- TP2 Partie 3 : 4-bit Ripple Carry Adder made of N full_adder blocks (figure 4).
--
--  A(3)B(3)      A(2)B(2)      A(1)B(1)      A(0)B(0)
--    |  |          |  |          |  |          |  |
--  [ FA3 ]<-C(3)-[ FA2 ]<-C(2)-[ FA1 ]<-C(1)-[ FA0 ]<- C(0)='0'
--   |   |          |             |             |
-- C(4)  S(3)      S(2)          S(1)          S(0)        S(4) = C(4) = last carry
--
-- NOTE: in the TP sheet, S is written "in"; it is of course an OUTPUT ("out").

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity rca_4bit is
    generic (N : INTEGER := 4);     -- generic = a parameter of the block (here: number of bits)
    Port ( A : in  STD_LOGIC_VECTOR (N-1 downto 0);   -- a bus of N wires: A(N-1) ... A(0)
           B : in  STD_LOGIC_VECTOR (N-1 downto 0);
           S : out STD_LOGIC_VECTOR (N   downto 0));  -- N+1 bits: the sum + the final carry
end rca_4bit;

architecture Structural of rca_4bit is

    component full_adder is
        Port ( A    : in  STD_LOGIC;
               B    : in  STD_LOGIC;
               Cin  : in  STD_LOGIC;
               S    : out STD_LOGIC;
               Cout : out STD_LOGIC);
    end component;

    -- C(i) = carry entering stage i.  C(0) is the first carry (= 0), C(N) is the last one.
    signal C : STD_LOGIC_VECTOR (N downto 0);

begin
    C(0) <= '0';

    -- "for ... generate" = copy the same block N times (i = 0, 1, ..., N-1).
    -- It is the same as writing FA0, FA1, FA2, FA3 by hand.
    stages : for i in 0 to N-1 generate
        FA : full_adder port map (A    => A(i),
                                  B    => B(i),
                                  Cin  => C(i),
                                  S    => S(i),
                                  Cout => C(i+1));
    end generate;

    S(N) <= C(N);   -- the last carry is the most significant bit of the result
end Structural;
