library ieee;
use ieee.std_logic_1164.all;

entity async_conditioner is
    generic (
        CLK_FREQUENCY : positive := 50_000_000;
        DEBOUNCE_TIME : time := 100 ms
    );
    port (
        clk : in std_logic;
        rst : in std_logic;
        async : in std_logic;
        sync : out std_logic
    );
end entity async_conditioner;

architecture async_conditioner_arch of async_conditioner is

    signal temp1 : std_logic := '0';
    signal temp2 : std_logic := '0';

begin


    synchronizer_component : entity work.synchronizer is
        port map (
            clk => clk,
            async => async,
            sync => temp1
        );


    debouncer_component : entity work.debouncer is
        generic map (
            CLK_FREQUENCY => CLK_FREQUENCY;
            DEBOUNCE_TIME => DEBOUNCE_TIME
        )
        port map (
            clk => clk,
            rst => rst,
            input => temp1,
            debounced => temp2
        );
    

    one_pulse_component : entity work.one_pulse is
        port map (
            clk => clk,
            rst => rst,
            input => temp2,
            pulse => sync
        );


end architecture async_conditioner_arch;