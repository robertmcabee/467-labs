library ieee;
use ieee.std_logic_1164.all;
use work.assert_pkg.all;
use work.print_pkg.all;

entity synchronizer_tb is
end entity synchronizer_tb;

architecture testbench of synchronizer_tb is

constant CLK_PERIOD : time := 10 ns;

component synchronizer is
port (
    clk : in std_logic;
    async : in std_logic;
    sync : out std_logic
);
end component synchronizer;

signal clk_tb : std_logic := '0';
signal async_tb : std_logic := '0';
signal sync_tb : std_logic := '0';

begin

dut : component synchronizer
    port map (
        clk => clk_tb,
        async => async_tb,
        sync => sync_tb
    );

clk_tb <= not clk_tb after CLK_PERIOD / 2;

-- Create the asynchronous input signal
async_stim : process
begin
wait for 0.5 * CLK_PERIOD;
async_tb <= '0';

-- Make async_tb transition to high between clock edges
wait for 0.25 * CLK_PERIOD;
async_tb <= '1';

-- async_tb will be low again after 2.75 clock periods
wait for 2 * CLK_PERIOD;
async_tb <= '0';

wait;
end process async_stim;

-- Checked the expected synchronized output waveform
check_output : process
begin

wait until rising_edge(clk_tb);
wait for 1 ns;
assert_eq(sync_tb, '0', "0 at first clock edge");

wait until rising_edge(clk_tb);
wait for 1 ns;
assert_eq(sync_tb, '0', "0 at second clock edge");

wait until rising_edge(clk_tb);
wait for 1 ns;
assert_eq(sync_tb, '1', "1 at third clock edge");

wait until rising_edge(clk_tb);
wait for 1 ns;
assert_eq(sync_tb, '1', "1 at fourth clock edge");

wait until rising_edge(clk_tb);
wait for 1 ns;
assert_eq(sync_tb, '0', "0 at fifth clock edge");

-- run for one extra clock cycle just so we can see the waveform better.
wait until rising_edge(clk_tb);
wait for 1 ns;

-- This tells the simulator to finish the simulation
std.env.finish;
end process check_output;

end architecture testbench;