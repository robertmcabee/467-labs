library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity led_patterns_avalon is
  port (
    clk : in std_logic;
    rst : in std_logic; --this is actually rst_n

    avs_read      : in std_logic;
    avs_write     : in std_logic;
    avs_address   : in std_logic_vector(1 downto 0);
    avs_readdata  : out std_logic_vector(31 downto 0);
    avs_writedata : in std_logic_vector(31 downto 0);

    push_button : in std_logic; --this is actually push_button_n
    switches : in std_logic_vector(3 downto 0);
    led : out std_logic_vector(7 downto 0)
  ) ;
end led_patterns_avalon ;

architecture arch of led_patterns_avalon is

signal sw_led_control : boolean := false;
signal base_period : unsigned(7 downto 0) := "01000000";
signal led_reg : std_logic_vector(7 downto 0) := "11011011";

begin
    led_patterns_component : entity work.led_patterns
        port map (
            clk            => clk,
            rst            => not rst,
            push_button    => not push_button,
            switches       => switches,
            sw_led_control => sw_led_control,
            base_period    => base_period,
            led_reg        => led_reg,
            led            => led
        );

    avalon_register_read : process(clk)
    begin
        if rising_edge(clk) and avs_read = '1' then
            case avs_address is
                when "00" =>
                    if sw_led_control then
                        avs_readdata <= (31 downto 1 => '0') & '1';
                    else
                        avs_readdata <= (others => '0');
                    end if;
                when "01" =>
                    avs_readdata <= (31 downto 8 => '0') & std_logic_vector(base_period);
                when "10" =>
                    avs_readdata <= (31 downto 8 => '0') & led_reg;
                when others =>
                    avs_readdata <= (others => '0');
            end case;
        end if;
    end process ;

    avalon_register_write : process(clk, rst)
    begin
        if rst = '0' then
            sw_led_control <= true;
            base_period <= "01000000";
            led_reg <= "11011011";
        elsif rising_edge(clk) and avs_write = '1' then
            case avs_address is
                when "00" =>
                    sw_led_control <= (avs_writedata(0) = '1');
                when "01" =>
                    base_period <= unsigned(avs_writedata(7 downto 0));
                when "10" =>
                    led_reg <= avs_writedata(7 downto 0);
                when others =>
                    null;
            end case;
        end if ;
    end process ;
  
end architecture;