library ieee;
use ieee.std_logic_1164.all;

entity one_pulse is
    port (
        clk   : in std_logic;
        rst   : in std_logic;
        input : in std_logic;
        pulse : out std_logic := '0'
    );
end entity one_pulse;

architecture one_pulse_arch of one_pulse is

    signal outputting : boolean := false;
    signal watching   : boolean := true;

begin

One_Pulse : process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                outputting <= false;
                watching <= true;
            else

                if input = '0' and not watching then
                    watching <= true;
                    outputting <= false;
                elsif input = '0' and watching then
                    watching <= true;
                    outputting <= false;
                elsif input = '1' and not watching then
                    watching <= false;
                    outputting <= false;
                elsif input = '1' and watching then
                    watching <= false;
                    outputting <= true;
                end if;

            end if;
        end if;
    end process One_Pulse;

pulse <= '1' when outputting else '0';

end architecture one_pulse_arch;