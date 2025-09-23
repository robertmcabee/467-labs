library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clock_generator is
  port (
    clk         : in std_logic; --50MHz
    base_period : in unsigned(7 downto 0); --u8.7
    clk_0       : out std_logic; -- toggles every 1/8 * base_period seconds
    clk_1       : out std_logic; -- toggles every 1/4 * base_period seconds
    clk_2       : out std_logic; -- toggles every 1/2 * base_period seconds
    clk_3       : out std_logic; -- toggles every 1 * base_period seconds
    clk_4       : out std_logic; -- toggles every 2 * base_period seconds
    clk_5       : out std_logic -- toggles every 4 * base_period seconds
  );
end clock_generator;

architecture clock_generator_arch of clock_generator is



signal clk_6_bit : unsigned(5 downto 0) := "000000";
signal cnt_limit : integer := 1;
signal cnt : integer := 0;

begin

Calculate_Limit : process(base_period)
begin
--- cnt_limit = base_period * clk per second * scaled to 7 fractional bits * 1/8
--- cnt_limit = base_period * 50_000_000/128 * 1/8
--- cnt_limit = base_period * 390625 * 1/8
    cnt_limit <= to_integer(base_period) * 48828;
end process Calculate_Limit;

Clock_Gen: process(clk)
begin
    if rising_edge(clk) then
        if cnt >= cnt_limit then
            cnt <= 0;
            clk_6_bit <= clk_6_bit + 1;
        else
            cnt <= cnt + 1;
        end if;
    end if;
end process Clock_Gen;

clk_0 <= clk_6_bit(0);
clk_1 <= clk_6_bit(1);
clk_2 <= clk_6_bit(2);
clk_3 <= clk_6_bit(3);
clk_4 <= clk_6_bit(4);
clk_5 <= clk_6_bit(5);

end architecture clock_generator_arch;