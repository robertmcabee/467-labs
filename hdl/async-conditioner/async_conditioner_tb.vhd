library ieee;
use ieee.std_logic_1164.all;
use work.assert_pkg.all;
use work.print_pkg.all;

entity async_conditioner_tb is
end entity async_conditioner_tb;

architecture testbench of async_conditioner_tb is

constant CLK_FREQUENCY : positive := 50_000_000;
constant DEBOUNCE_TIME : time := 500 ns;

component async_conditioner is
    generic (
        CLK_FREQUENCY : positive;
        DEBOUNCE_TIME : time
    );
    port (
        clk : in std_logic;
        rst : in std_logic;
        async : in std_logic;
        sync : out std_logic
    );
end component async_conditioner;

signal clk_tb : std_logic := '0';
signal rst_tb : std_logic := '0';
signal async_tb : std_logic := '0';
signal sync_tb : std_logic := '0';

begin

dut : component async_conditioner
    generic map (
        CLK_FREQUENCY <= CLK_FREQUENCY,
        DEBOUNCE_TIME <= DEBOUNCE_TIME
    )
    port map (
        clk => clk_tb,
        rst => rst_tb,
        async => async_tb,
        sync => sync_tb
    );

clk_tb <= not clk_tb after CLK_FREQUENCY * 2;

async_stim : process
begin
    wait for 0.3 * CLK_PERIOD;
    input_tb <= '1';
    wait for 0.3 * CLK_PERIOD;
    input_tb <= '0';
    wait for 0.15 * CLK_PERIOD;
    input_tb <= '1';
    wait for 0.15 * CLK_PERIOD;
    input_tb <= '0';

    wait;
end process async_stim;

-- Checked the expected synchronized output waveform
check_output : process
begin
    print("Beginning async_conditioner tests.");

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