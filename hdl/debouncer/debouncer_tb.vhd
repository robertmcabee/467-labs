-- Debouncer testbench
--
-- Copyright (c) Trevor Vannoy 2024
-- SPDX-License-Identifier: MIT

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;
use work.tb_pkg.all;

entity debouncer_tb is
end entity debouncer_tb;

architecture testbench of debouncer_tb is

  constant CLK_FREQUENCY : positive := (1 sec / CLK_PERIOD);

  signal clk_tb       : std_logic := '0';
  signal rst_tb       : std_logic := '0';
  signal bouncer_tb   : std_logic := '0';
  signal debounced_tb : std_logic := '0';

  constant BOUNCE_PERIOD : time := 100 ns;

  constant DEBOUNCE_TIME_1US       : time    := 1000 ns;
  constant DEBOUNCE_CYCLES_1US     : natural := DEBOUNCE_TIME_1US / BOUNCE_PERIOD;
  constant DEBOUNCE_CLK_CYCLES_1US : natural := DEBOUNCE_TIME_1US / CLK_PERIOD;

  constant IDLE_CYCLES : natural := 20;

  procedure bounce_signal (
    signal bounce          : inout std_logic;
    constant BOUNCE_CYCLES : natural;
    constant FINAL_VALUE   : std_logic
  ) is

    -- If BOUNCE_CYCLES is not an integer multiple of 4, the division
    -- operation will only return the integer part (i.e., perform a floor
    -- operation). Thus, we need to calculate how many cycles are remaining
    -- after waiting for 3 * BOUNCE_CYCLES_BY_4 BOUNCE_PERIODs. If BOUNCE_CYCLES
    -- is an integer multiple of 4, then REMAINING_CYCLES will be equal to
    -- BOUNCE_CYCLES_BY_4.
    constant BOUNCE_CYCLES_BY_4 : natural := BOUNCE_CYCLES / 4;
    constant REMAINING_CYCLES   : natural := BOUNCE_CYCLES - (3 * BOUNCE_CYCLES_BY_4);

  begin
    -- Toggle the bouncing input quickly for ~1/4 of the debounce time
    for i in 1 to BOUNCE_CYCLES_BY_4 loop
      bounce <= not bounce;
      wait for BOUNCE_PERIOD;
    end loop;

    -- Toggle the bouncing input slowly for ~1/2 of the debounce time
    for i in 1 to BOUNCE_CYCLES_BY_4 loop
      bounce <= not bounce;
      wait for 2 * BOUNCE_PERIOD;
    end loop;

    -- Settle at the final value for the rest of the debounce time
    bounce <= FINAL_VALUE;
    wait for REMAINING_CYCLES * BOUNCE_PERIOD;

  end procedure bounce_signal;

begin

  duv : entity work.debouncer
    generic map (
      CLK_FREQUENCY => CLK_FREQUENCY,
      DEBOUNCE_TIME => DEBOUNCE_TIME_1US
    )
    port map (
      clk       => clk_tb,
      rst       => rst_tb,
      input     => bouncer_tb,
      debounced => debounced_tb
    );

  clk_tb <= not clk_tb after CLK_PERIOD / 2;

  -- Reset at the beginning of the tests to make sure the debouncers
  -- are in their reset/idle state.
  -- wait_for_clock_edge(clk_tb);
  rst_tb <= '1', '0' after 50 ns;

  stimuli_generator : process is
  begin

    -- Let the input sit low for a while
    wait_for_clock_edges(clk_tb, IDLE_CYCLES);

    -- Transition the bouncing signal on the falling edges of the clock
    wait until falling_edge(clk_tb);

    -- Press the button
    bounce_signal(bouncer_tb, DEBOUNCE_CYCLES_1US, '1');

    -- Hold the button for an extra debounce time
    wait_for_clock_edges(clk_tb, DEBOUNCE_CLK_CYCLES_1US);

    -- Transition the bouncing signal on the falling edges of the clock
    wait until falling_edge(clk_tb);

    -- Release the button
    bounce_signal(bouncer_tb, DEBOUNCE_CYCLES_1US, '0');

    -- Keep the button unpressed for an extra debounce time
    wait_for_clock_edges(clk_tb, DEBOUNCE_CLK_CYCLES_1US);

    -- Transition the bouncing signal on the falling edges of the clock
    wait until falling_edge(clk_tb);

    -- Press the button again, but release it right after the debounce time
    -- is up; this makes sure the debouncer is not debouncing for longer than
    -- it is supposed to.
    bounce_signal(bouncer_tb, DEBOUNCE_CYCLES_1US, '1');
    bounce_signal(bouncer_tb, DEBOUNCE_CYCLES_1US, '0');

    -- Wait a few clock cycles to allow for the release debounce time to be done
    wait_for_clock_edges(clk_tb, IDLE_CYCLES);

    -- Transition the bouncing signal on the falling edges of the clock
    wait until falling_edge(clk_tb);

    -- Make sure the debouncer works even if the final value during the
    -- initial-press debounce time is 0 (e.g., the button was pressed
    -- and released before the debounce time was up, or somehow settled
    -- in an unpressed state). In other words, make sure the debouncer
    -- output stays high for the whole debounce time, .
    -- NOTE: this test relies on the fact that bouncer_tb = '0' right before
    -- running this procedure, that way the first toggle sets bouncer_tb = '1'.
    bouncer_tb <= '0';
    bounce_signal(bouncer_tb, DEBOUNCE_CYCLES_1US, '0');

    std.env.finish;
  end process stimuli_generator;

  response_checker : process is

    -- To view this variable in the Questa waveform display, you need to
    -- turn on "apply full visibility to all modules (full debug mode)" in
    -- the Optimization Options dialog.
    variable debounced_expected : std_logic := '0';

  begin

    print("----------------------------------------------------");
    print("testing debouncer with debounce time = " & to_string(DEBOUNCE_TIME_1US));
    print("----------------------------------------------------");

    -- before the button has been pressed
    print("test: before button pressed");

    for i in 1 to IDLE_CYCLES loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '0';
      assert_eq(debounced_tb, debounced_expected, "before button pressed");
    end loop;

    -- while the button is pressed and is bouncing
    print("test: while pressed and bouncing");

    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '1';
      assert_eq(debounced_tb, debounced_expected, "while pressed and bouncing");
    end loop;

    -- while the button is being held
    print("test: while button held");

    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '1';
      assert_eq(debounced_tb, debounced_expected, "while button held");
    end loop;

    -- while the button is being released and is bouncing
    print("test: while released and bouncing");

    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '0';
      assert_eq(debounced_tb, debounced_expected, "while released and bouncing");
    end loop;

    -- after the button has been released and stopped bouncing
    print("test: after button released");

    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '0';
      assert_eq(debounced_tb, debounced_expected, "after button released");
    end loop;

    print("test: make sure debouncer debounces for correct time");

    -- while the button is pressed and is bouncing
    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '1';
      assert_eq(debounced_tb, debounced_expected, "while pressed and bouncing");
    end loop;

    -- while the button is being released and is bouncing
    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '0';
      assert_eq(debounced_tb, debounced_expected, "while released and bouncing");
    end loop;

    -- Wait a few clock cycles to allow for the release debounce time to be done
    wait_for_clock_edges(clk_tb, IDLE_CYCLES);

    print("test: make sure debouncer remains high for entire debounce time");

    for i in 1 to DEBOUNCE_CLK_CYCLES_1US loop
      wait_for_clock_edge(clk_tb);
      debounced_expected := '1';
      assert_eq(debounced_tb, debounced_expected, "remains high for entire debounce time");
    end loop;

    -- XXX: For some reason, this process is ahead of the other process by half
    -- of a clock cycle. This is probably because the bouncing signal is aligned
    -- to the falling edge of the clock. Rather than making the two processes last
    -- for the same amount of time, I'm just suspending this process so it doesn't
    -- start back at the beginning.
    wait;
  end process response_checker;

end architecture testbench;
