library ieee;
use ieee.std_logic_1164.all;
use work.print_pkg.all;
use work.assert_pkg.all;
use work.tb_pkg.all;

entity timed_counter_tb is
end entity timed_counter_tb;

architecture testbench of timed_counter_tb is

component timed_counter is
    generic (
        CLK_FREQUENCY : natural := 50_000_000;
        COUNT_TIME : time
    );
    port (
        clk    : in std_logic;
        enable : in boolean;
        done   : out boolean
    );
end component timed_counter;

signal clk_tb : std_logic := '0';

signal enable_100ns_tb : boolean := false;
signal done_100ns_tb : boolean;
constant HUNDRED_NS : time := 100 ns;

signal enable_130ns_tb : boolean := false;
signal done_130ns_tb : boolean;
constant ONETHIRTY_NS : time := 130 ns;

begin

dut_100ns_counter : component timed_counter
generic map (
    CLK_FREQUENCY => (1 sec / CLK_PERIOD),
    COUNT_TIME    => HUNDRED_NS
)
port map (
    clk    => clk_tb,
    enable => enable_100ns_tb,
    done   => done_100ns_tb
);

dut_130ns_counter : component timed_counter
generic map (
    CLK_FREQUENCY => (1 sec / CLK_PERIOD),
    COUNT_TIME    => ONETHIRTY_NS
)
port map (
    clk    => clk_tb,
    enable => enable_130ns_tb,
    done   => done_130ns_tb
);

clk_tb <= not clk_tb after CLK_PERIOD / 2;

stimuli_and_checker : process
    begin

    ----------------------------------------------
        --100ms tests
    ----------------------------------------------

    print("testing 100 ns timer: enabled");
    wait_for_clock_edge(clk_tb);
    enable_100ns_tb <= true;

    -- Loop for enough clock cycles to have the done output go high.
    -- There should be 5 clock cycles between enable being latched in
    -- and the done output going high. That means we have 6 rising clock
    -- edges that we need to test.
    for clock_cycle in 0 to ((HUNDRED_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_true(done_100ns_tb, "ERROR: Not done");
    enable_100ns_tb <= false;
    wait_for_clock_edge(clk_tb);

    ----------------------------------------------
    
    enable_100ns_tb <= true;
    print("testing 100 ns timer: disabled");
    for clock_cycle in 0 to ((HUNDRED_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        assert_false(done_100ns_tb, "ERROR: Done early");
    end loop;
    wait_for_clock_edge(clk_tb);
    enable_100ns_tb <= false;
    wait_for_clock_edge(clk_tb);
    assert_false(done_100ns_tb, "ERROR: Done stayed on for more than one clock cycle");
    wait_for_clock_edge(clk_tb);

    ----------------------------------------------

    enable_100ns_tb <= true;
    print("testing 100 ns timer: multiple periods");
    for clock_cycle in 0 to ((HUNDRED_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        assert_false(done_100ns_tb, "ERROR: Done early");
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_true(done_100ns_tb, "ERROR: Not done");
    for clock_cycle in 0 to ((HUNDRED_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        assert_false(done_100ns_tb, "ERROR: Done early");
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_true(done_100ns_tb, "ERROR: Not done");
    enable_100ns_tb <= false;
    wait_for_clock_edge(clk_tb);
    assert_false(done_100ns_tb, "ERROR: Done stayed on for more than one clock cycle");

    enable_100ns_tb <= true;
    print("testing 100 ns timer: disable resets counter");
    for clock_cycle in 0 to ((HUNDRED_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        if clock_cycle = 2 then
            enable_100ns_tb <= false;
        else
            enable_100ns_tb <= true;
        end if;
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_false(done_100ns_tb, "ERROR: Not disabled by toggling enable for one clock cycle");
    wait_for_clock_edge(clk_tb);
    assert_false(done_100ns_tb, "ERROR: Not disabled by toggling enable for one clock cycle");
 
    print("100ms tests are done.");
    enable_100ns_tb <= false;

    ----------------------------------------------
        --130ms tests
    ----------------------------------------------

    print("testing 130 ns timer: enabled");
    wait_for_clock_edge(clk_tb);
    enable_130ns_tb <= true;

    -- Loop for enough clock cycles to have the done output go high.
    -- There should be 5 clock cycles between enable being latched in
    -- and the done output going high. That means we have 6 rising clock
    -- edges that we need to test.
    for clock_cycle in 0 to ((ONETHIRTY_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_true(done_130ns_tb, "ERROR: Not done");
    enable_130ns_tb <= false;
    wait_for_clock_edge(clk_tb);

    ----------------------------------------------
    
    enable_130ns_tb <= true;
    print("testing 130 ns timer: disabled");
    for clock_cycle in 0 to ((ONETHIRTY_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        assert_false(done_130ns_tb, "ERROR: Done early");
    end loop;
    wait_for_clock_edge(clk_tb);
    enable_130ns_tb <= false;
    wait_for_clock_edge(clk_tb);
    assert_false(done_130ns_tb, "ERROR: Done stayed on for more than one clock cycle");
    wait_for_clock_edge(clk_tb);

    ----------------------------------------------

    enable_130ns_tb <= true;
    print("testing 130 ns timer: multiple periods");
    for clock_cycle in 0 to ((ONETHIRTY_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        assert_false(done_130ns_tb, "ERROR: Done early");
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_true(done_130ns_tb, "ERROR: Not done");
    for clock_cycle in 0 to ((ONETHIRTY_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        assert_false(done_130ns_tb, "ERROR: Done early");
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_true(done_130ns_tb, "ERROR: Not done");
    enable_130ns_tb <= false;
    wait_for_clock_edge(clk_tb);
    assert_false(done_130ns_tb, "ERROR: Done stayed on for more than one clock cycle");

    enable_130ns_tb <= true;
    print("testing 130 ns timer: disable resets counter");
    for clock_cycle in 0 to ((ONETHIRTY_NS / CLK_PERIOD) - 1) loop
        wait_for_clock_edge(clk_tb);
        if clock_cycle = 2 then
            enable_130ns_tb <= false;
        else
            enable_130ns_tb <= true;
        end if;
    end loop;
    wait_for_clock_edge(clk_tb);
    assert_false(done_130ns_tb, "ERROR: Not disabled by toggling enable for one clock cycle");
    wait_for_clock_edge(clk_tb);
    assert_false(done_130ns_tb, "ERROR: Not disabled by toggling enable for one clock cycle");

    print("130 ms tests are done.");
    std.env.finish;

end process stimuli_and_checker;

end architecture testbench;