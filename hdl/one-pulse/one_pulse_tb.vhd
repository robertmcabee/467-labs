library ieee;
use ieee.std_logic_1164.all;
use work.assert_pkg.all;
use work.print_pkg.all;

entity one_pulse_tb is
end entity one_pulse_tb;

architecture testbench of one_pulse_tb is

constant CLK_PERIOD : time := 1000 ns;

component one_pulse is
    port (
        clk   : in std_logic;
        rst   : in std_logic;
        input : in std_logic;
        pulse : out std_logic
    );
end component one_pulse;

signal clk_tb : std_logic := '0';
signal rst_tb : std_logic := '0';
signal input_tb : std_logic := '0';
signal pulse_tb : std_logic := '0';

begin

dut : component one_pulse
    port map (
        clk => clk_tb,
        rst => rst_tb,
        input => input_tb,
        pulse => pulse_tb
    );

clk_tb <= not clk_tb after CLK_PERIOD / 2;


async_stim : process
begin
    wait for 0.5 * CLK_PERIOD;

    input_tb <= '1';
    wait for 1 * CLK_PERIOD;

    input_tb <= '0';
    wait for 1 * CLK_PERIOD;

    input_tb <= '1';
    wait for 2 * CLK_PERIOD;

    input_tb <= '0';
    wait for 1 * CLK_PERIOD;

    input_tb <= '1';
    wait for 3 * CLK_PERIOD;

    input_tb <= '0';

    wait;
end process async_stim;

-- Checked the expected synchronized output waveform
check_output : process
begin
    print("Beginning one_pulse tests.");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', pulse_tb, "off at edge 1");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('1', pulse_tb, "pulse at edge 2");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', pulse_tb, "off at edge 3");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('1', pulse_tb, "pulse at edge 4");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', pulse_tb, "off at edge 5");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', pulse_tb, "off at edge 6");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('1', pulse_tb, "pulse at edge 7");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    assert_eq('0', pulse_tb, "off at edge 8");

    wait until rising_edge(clk_tb);
    wait for 1 ns;
    wait until rising_edge(clk_tb);
    wait for 1 ns;


    print("Tests are done.");
    std.env.finish;
end process check_output;

end architecture testbench;