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


constant COUNT_LIMIT : integer := integer(DEBOUNCE_TIME / (1 sec / CLK_FREQUENCY));
signal count : integer range 0 to COUNT_LIMIT := 0;
signal stable : std_logic := '0';
signal ignoring : boolean := false;


begin

    Debounce_Process : process(clk)
        begin
            if rising_edge(clk) then

                if rst = '1' then 
                    -- reset
                    stable <= '0';
                    debounced <= '0';
                    count <= 0;
                    ignoring <= false;

                elsif (ignoring) and (count = COUNT_LIMIT) 
                    -- end of debounce time
                    stable <= input;
                    debounced <= input;
                    ignoring <= false;
                    count <= 0;

                elsif (input != stable) and (not ignoring) 
                    -- input has changed, time to start debouncing
                    ignoring <= true;
                    debounced <= input;
                    stable <= input;

                elsif (ignoring)
                    -- not enough time has passed, increment count
                    count <= count + 1;

            end if;
    end process Debounce_Process;

end architecture debouncer_arch;
