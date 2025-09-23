library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_pattern_4 is
    port (
        clk : in std_logic;
        led : out std_logic_vector(6 downto 0)
    );
end entity led_pattern_4;


architecture led_pattern_4_arch of led_pattern_4 is

signal led_state : unsigned(6 downto 0) := "1111111";

begin

next_pattern : process( clk )
begin
    if rising_edge(clk) then
        if led_state = "1111111" then
            led_state <= "0000000";
        else
            led_state <= "1111111";
        end if ;
    end if ;
end process next_pattern; 

led <= std_logic_vector(led_state);

end architecture led_pattern_4_arch;