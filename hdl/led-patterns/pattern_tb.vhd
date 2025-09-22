library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;

entity pattern_tb is
end entity;

architecture arch of pattern_tb is

constant CLK_FREQUENCY : positive := 50_000_000;
constant CLK_PERIOD    : time := 1 sec / CLK_FREQUENCY;

signal clk_tb : std_logic := '0'; 

signal led_0 : std_logic_vector(6 downto 0);
signal led_1 : std_logic_vector(6 downto 0);
signal led_2 : std_logic_vector(6 downto 0);
signal led_0 : std_logic_vector(6 downto 0);
signal led_3 : std_logic_vector(6 downto 0);
signal led_4 : std_logic_vector(6 downto 0);

begin

clk_tb <= not clk_tb after CLK_PERIOD / 2;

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
        clk => clk_eigth,
        led => pattern_3
    );

Pattern_4_Entity : entity work.led_pattern_4
    port map (
        clk => clk_quadruple,
        led => pattern_4
    );

end architecture;