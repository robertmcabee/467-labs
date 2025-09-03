library ieee;

use ieee.std_logic_1164.all;

entity synchronizer is
    port (
    clk : in std_logic;
    async : in std_logic;
    sync : out std_logic
    );
end entity synchronizer;

architecture synchronizer_arch of synchronizer is

signal Q1, Q2 : std_logic := '0';

begin

process(clk)
    begin
        if rising_edge(clk) then
            Q1 <= async;
            Q2 <= Q1;
        end if;
end process;

sync <= Q2;

end architecture synchronizer_arch;
