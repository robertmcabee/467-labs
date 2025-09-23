library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.assert_pkg.all;
use work.print_pkg.all;

entity clock_generator_tb is
end entity clock_generator_tb;

architecture testbench of clock_generator_tb is

constant CLK_FREQUENCY : positive := 50_000_000;
constant CLK_PERIOD    : time := 1 sec / CLK_FREQUENCY;

signal clk_tb         : std_logic := '0'; 
signal base_period_tb : unsigned(7 downto 0) := "00000001";
signal clk_0_tb       : std_logic;
signal clk_1_tb       : std_logic;
signal clk_2_tb       : std_logic;
signal clk_3_tb       : std_logic;
signal clk_4_tb       : std_logic;
signal clk_5_tb       : std_logic;

begin

dut : entity work.clock_generator
    port map (
        clk => clk_tb,
        base_period => base_period_tb,
        clk_0 => clk_0_tb,
        clk_1 => clk_1_tb,
        clk_2 => clk_2_tb,
        clk_3 => clk_3_tb,
        clk_4 => clk_4_tb,
        clk_5 => clk_5_tb
    );

clk_tb <= not clk_tb after CLK_PERIOD / 2;

end architecture testbench;