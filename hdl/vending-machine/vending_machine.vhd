library ieee;
use ieee.std_logic_1164.all;

entity vending_machine is
port (
    clk      : in std_logic;
    rst      : in std_logic;
    nickel   : in std_logic;
    dime     : in std_logic;
    dispense : out std_logic;
    amount   : out natural range 0 to 15
);
end entity vending_machine;

architecture vending_machine_arch of vending_machine is

type State_Type is (S0, S5, S10, S15);
signal current_state, next_state : State_Type;

begin

STATE_MEMORY : process (clk, rst)
    begin
        if (rst = '1') then
            current_state <= S0;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
end process STATE_MEMORY;

NEXT_STATE_LOGIC : process (current_state, nickel, dime)
    begin
        case (current_state) is

            when S0 =>
                if (dime = '1') then
                    next_state <= S10;
                elsif (nickel = '1') then
                    next_state <= S5;
                else
                    next_state <= S0;
                end if;

            when S5 =>
                if (dime = '1') then
                    next_state <= S15;
                elsif (nickel = '1') then
                    next_state <= S10;
                else
                    next_state <= S5;
                end if;

            when S10 =>
                if (dime = '1') then
                    next_state <= S15;
                elsif (nickel = '1') then
                    next_state <= S15;
                else
                    next_state <= S10;
                end if;

            when S15 =>
                next_state <= S0;

        end case;
end process NEXT_STATE_LOGIC;     

OUTPUT_LOGIC : process (current_state, nickel, dime)
    begin
        case (current_state) is
            when S0 =>
                dispense <= '0';
                amount <= 0;
            when S5 =>
                dispense <= '0';
                amount <= 5;
            when S10 =>
                dispense <= '0';
                amount <= 10;
            when S15 =>
                dispense <= '1';
                amount <= 15;
        end case; 
end process OUTPUT_LOGIC;

end architecture vending_machine_arch;
