library ieee;
use ieee.std_logic_1164.all;
use work.assert_pkg.all;
use work.print_pkg.all;

entity async_conditioner_tb is
end entity async_conditioner_tb;

architecture testbench of async_conditioner_tb is

constant CLK_FREQUENCY : positive := 50_000_000;
constant DEBOUNCE_TIME : time := 100 ns;
constant CLK_PERIOD    : time := 1 sec / CLK_FREQUENCY;

signal clk_tb : std_logic := '0';
signal rst_tb : std_logic := '0';
signal async_tb : std_logic := '0';
signal sync_tb : std_logic := '0';

begin

dut : entity work.async_conditioner
    generic map (
        CLK_FREQUENCY => CLK_FREQUENCY,
        DEBOUNCE_TIME => DEBOUNCE_TIME
    )
    port map (
        clk => clk_tb,
        rst => rst_tb,
        async => async_tb,
        sync => sync_tb
    );

clk_tb <= not clk_tb after CLK_PERIOD / 2;

async_stim : process
begin
    wait for 0.3 * CLK_PERIOD;
    async_tb <= '1';
    wait for 3.1 * CLK_PERIOD;
    async_tb <= '0';
    wait for 0.2 * CLK_PERIOD;
    async_tb <= '1';
    wait for 0.3 * CLK_PERIOD;
    async_tb <= '0';
    wait for 0.1 * CLK_PERIOD;
    async_tb <= '1';
    wait for 0.1 * CLK_PERIOD;
    async_tb <= '0';

    wait;
end process async_stim;

-- Checked the expected synchronized output waveform
check_output : process
begin
    print("Beginning async_conditioner tests.");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', sync_tb, "ERROR: s/b off.");
    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', sync_tb, "ERROR: s/b off.");
    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', sync_tb, "ERROR: s/b off.");
    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('1', sync_tb, "ERROR: should pulse");

    wait until rising_edge(clk_tb);
    wait for 1 ns;

    wait until rising_edge(clk_tb);
    wait for 1 ns;

    wait until rising_edge(clk_tb);
    wait for 1 ns;

    wait until rising_edge(clk_tb);
    wait for 1 ns;

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    wait until rising_edge(clk_tb);
    wait for 1 ns;


    print("Tests are done.");
    std.env.finish;
end process check_output;

end architecture testbench;