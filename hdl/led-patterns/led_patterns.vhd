library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

---------------------------------------------------------------------------------------------------------------------------------

entity led_patterns is
    port (
        clk            : in std_logic; --50MHz FPGA clock
        rst            : in std_logic; --Active-high system reset
        push_button    : in std_logic; --Push button signal used to trigger state changes
        switches       : in std_logic_vector(3 downto 0); --used to select an LED pattern
        sw_led_control : in boolean; --whether or not led_reg is displayed on led
        base_period    : in unsigned(7 downto 0); --u8.7 number that sets the base transition period for the LED patterns
        led_reg        : in std_logic_vector(7 downto 0); --Register that gets displayed on the LEDs when sw_led_control is true
        led            : out std_logic_vector(7 downto 0) --Output signal to drive to the DE10-Nano’s LED array
    );
end entity led_patterns;

---------------------------------------------------------------------------------------------------------------------------------

architecture led_patterns_arch of led_patterns is

signal clk_quadruple : std_logic;
signal clk_double    : std_logic;
signal clk_base      : std_logic;
signal clk_half      : std_logic;
signal clk_quarter   : std_logic;
signal clk_eighth     : std_logic;

signal pattern_0 : std_logic_vector(6 downto 0);
signal pattern_1 : std_logic_vector(6 downto 0);
signal pattern_2 : std_logic_vector(6 downto 0);
signal pattern_3 : std_logic_vector(6 downto 0);
signal pattern_4 : std_logic_vector(6 downto 0);

signal state_transition_pulse : std_logic := '0';
signal is_counting : boolean := false;
signal is_done : boolean := false;

type State_Type is (state_wait, state_0, state_1, state_2, state_3, state_4);
signal current_state, next_state : State_Type;

begin  -- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - --



Pattern_0_Entity : entity work.led_pattern_0
    port map (
        clk => clk_half,
        led => pattern_0
    );

Pattern_1_Entity : entity work.led_pattern_1
    port map (
        clk => clk_quarter,
        led => pattern_1
    );

Pattern_2_Entity : entity work.led_pattern_2
    port map (
        clk => clk_double,
        led => pattern_2
    );

Pattern_3_Entity : entity work.led_pattern_3
    port map (
        clk => clk_eighth,
        led => pattern_3
    );

Pattern_4_Entity : entity work.led_pattern_4
    port map (
        clk => clk_quadruple,
        led => pattern_4
    );

Async_Conditioner : entity work.async_conditioner
    generic map (
        CLK_FREQUENCY => 50_000_000,
        DEBOUNCE_TIME => 1000 ms
    )
    port map (
        clk => clk,
        rst => rst,
        async => push_button,
        sync => state_transition_pulse
    );

Timed_Couter : entity work.timed_counter
    generic map (
        CLK_FREQUENCY => 50_000_000,
        COUNT_TIME => 1 sec
    )
    port map (
        clk => clk,
        enable => is_counting,
        done => is_done
    );

Clock_Generator : entity work.clock_generator
    port map (
        clk => clk,
        base_period => base_period,
        clk_0 => clk_eighth,
        clk_1 => clk_quarter,
        clk_2 => clk_half,
        clk_3 => clk_base,
        clk_4 => clk_double,
        clk_5 => clk_quadruple
    );

Is_Counting_Logic : process(clk, rst)
begin
    if rst = '1' then
        is_counting <= false;
    elsif rising_edge(clk) then
        case current_state is
            when state_wait =>
                if is_done = true then
                    is_counting <= false;
                else
                    is_counting <= true;
                end if;
            when others =>
                is_counting <= false;
        end case;
    end if;
end process Is_Counting_Logic;

STATE_MEMORY : process (clk, rst)
    begin
        if (rst = '1') then
            current_state <= state_wait;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
end process STATE_MEMORY;

NEXT_STATE_LOGIC : process (current_state, state_transition_pulse, switches, is_done)
    begin
        case (current_state) is
            when state_wait =>
                if is_done then
                    case(switches) is
                        when "0000" =>
                            next_state <= state_0;
                        when "0001" =>
                            next_state <= state_1;
                        when "0010" =>
                            next_state <= state_2;
                        when "0011" =>
                            next_state <= state_3;
                        when "0100" =>
                            next_state <= state_4;
                        when others =>
                            next_state <= state_wait;
                    end case ;
                else
                    next_state <= state_wait;
                end if ;

            when state_0 =>
                if state_transition_pulse = '1' then
                    next_state <= state_wait;
                else
                    next_state <= state_0;
                end if ;

            when state_1 =>
                if state_transition_pulse = '1' then
                    next_state <= state_wait;
                else
                    next_state <= state_1;
                end if ;

            when state_2 =>
                if state_transition_pulse = '1' then
                    next_state <= state_wait;
                else
                    next_state <= state_2;
                end if ;

            when state_3 =>
                if state_transition_pulse = '1' then
                    next_state <= state_wait;
                else
                    next_state <= state_3;
                end if ;

            when state_4 =>
                if state_transition_pulse = '1' then
                    next_state <= state_wait;
                else
                    next_state <= state_4;
                end if ;

        end case;
end process NEXT_STATE_LOGIC;     

OUTPUT_LOGIC : process (current_state)
begin
    if sw_led_control = true then
        led <= led_reg;
    else
        led(7) <= clk_base;
        case (current_state) is
            when state_wait =>
                led(6 downto 0) <= switches & "000";
            when state_0 =>
                led(6 downto 0) <= pattern_0;
            when state_1 =>
                led(6 downto 0) <= pattern_1;
            when state_2 =>
                led(6 downto 0) <= pattern_2;
            when state_3 =>
                led(6 downto 0) <= pattern_3;
            when state_4 =>
                led(6 downto 0) <= pattern_4;
        end case; 
    end if ;
end process OUTPUT_LOGIC;



end architecture led_patterns_arch;