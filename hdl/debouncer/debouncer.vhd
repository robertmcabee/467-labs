library ieee;
use ieee.std_logic_1164.all;

entity debouncer is
    generic (
        CLK_FREQUENCY : positive := 50_000_000;
        DEBOUNCE_TIME : time     := 100 ms
    );
    port (
        clk       : in std_logic;
        rst       : in std_logic;
        input     : in std_logic;
        debounced : out std_logic
    );
end entity debouncer;

architecture debouncer_arch of debouncer is


constant COUNT_LIMIT : integer := integer(DEBOUNCE_TIME / (1 sec / CLK_FREQUENCY)) - 1;
signal count : integer range 0 to COUNT_LIMIT := 0;
signal stable : std_logic := '0'; -- always equivalent to `debounced` output
signal ignoring : boolean := false;


begin

    Debounce_Process : process(clk)
        begin
            if rising_edge(clk) then

                if rst = '1' then 
                    -- reset
                    stable <= '0';
                    count <= 0;
                    ignoring <= false;

                elsif (ignoring) and (count = COUNT_LIMIT) and (input /= stable) then
                    -- end of debounce time and the input has changed
                    count <= 0;
                    stable <= input;

                elsif (ignoring) and (count = COUNT_LIMIT) then
                    -- end of debounce time
                    ignoring <= false;
                    count <= 0;

                elsif (input /= stable) and (not ignoring) then
                    -- input has changed, so time to start debouncing
                    ignoring <= true;
                    stable <= input;

                elsif (ignoring) then
                    -- not enough time has passed, so increment count
                    count <= count + 1;

                end if;
            end if;
    end process Debounce_Process;

    debounced <= stable;

end architecture debouncer_arch;
