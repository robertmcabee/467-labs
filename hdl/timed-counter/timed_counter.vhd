library ieee;
use ieee.std_logic_1164.all;

entity timed_counter is
    generic (
        CLK_FREQUENCY : natural := 50_000_000;
        COUNT_TIME : time
    );
    port (
        clk    : in std_logic;
        enable : in boolean;
        done   : out boolean
    );
end entity timed_counter;

architecture timed_counter_arch of timed_counter is

constant COUNT_LIMIT : integer := integer(COUNT_TIME / (1 sec / CLK_FREQUENCY));
signal count : integer range 0 to COUNT_LIMIT := 0;

begin

Count_Process : process (clk)
    begin
        if rising_edge(clk) then
            if enable = true then
                if (COUNT_LIMIT = count) then
                    done <= true;
                    count <= count + 1;
                else
                    count <= count + 1;
                    done <= false;
                end if;
            else
                count <= 0;
                done <= false;
            end if;
        end if;
end process Count_Process;

end architecture timed_counter_arch;