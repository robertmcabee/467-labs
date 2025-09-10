library ieee;
use ieee.std_logic_1164.all;

entity timed_counter is
    generic (
        CLK_FREQUENCY : natural := 50_000_000;
        COUNT_TIME : time
    );
    port (
        clk    : in std_logic;
        enable : in boolean;
        done   : out boolean
    );
end entity timed_counter;

