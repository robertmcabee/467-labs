library ieee;

use ieee.std_logic_1164.all;

entity synchronizer is
    port (
    clk : in std_logic;
    async : in std_logic;
    sync : out std_logic
    );
end entity synchronizer;

signal Q1 : std_logic;

architecture synchronizer_arch of synchronizer is

process(clk)
    begin
        if rising_edge(clk) then
            -- output <= input
            Q1 <= async
            sync <= Q1
        end if;
end process;

end architecture;