library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.print_pkg.all;
use work.assert_pkg.all;

entity vhdl_math_practice_tb is
end entity vhdl_math_practice_tb;

architecture tb of vhdl_math_practice_tb is

begin

  test_cases : process

    -- NOTE: I used variables instead of signals because variable
    -- assignments are non-blocking. This means that the assignments
    -- happen immediately, unlike how signal assignments only take
    -- effect at the end of a process.

    -- IMPORTANT: variable assignments use := instead of <=

    -- test case 1 variables
    variable tc1_op1      : signed(4 downto 0) := to_signed(-3, 5);
    variable tc1_op2      : signed(2 downto 0) := to_signed(2, 3);
    variable tc1_result   : signed(4 downto 0) := tc1_op1 + tc1_op2;
    constant TC1_EXPECTED : signed(4 downto 0) := to_signed(-1, tc1_result'length);

    -- -- test case 2 variables
    variable tc2_op1      : unsigned(7 downto 0) := "10000000";
    variable tc2_result   : unsigned(7 downto 0) := shift_right(tc2_op1, 3);
    constant TC2_EXPECTED : unsigned(7 downto 0) := "00010000";

    -- test case 3 variables
    variable tc3_op1      : unsigned(31 downto 0) := to_unsigned(12345678, 32);
    variable tc3_op2      : unsigned(4 downto 0) := to_unsigned(5, 5);
    variable tc3_result   : unsigned(36 downto 0) := tc3_op1 * tc3_op2;
    constant TC3_EXPECTED : unsigned(36 downto 0) := to_unsigned(5 * 12345678, tc3_result'length);

    -- test case 4 variables
    variable tc4_a        : unsigned(3 downto 0) := "1011"; -- 1.375  :a:  u4.3
    variable tc4_b        : unsigned(2 downto 0) := "101";  -- 2.5    :b:  u3.1
    variable tc4_c        : unsigned(3 downto 0) := "0010"; -- 1      :c:  u4.1
    variable tc4_temp     : unsigned(7 downto 0) := tc4_a * (tc4_b + tc4_c);
    variable tc4_result   : unsigned(5 downto 0) := '0' & tc4_temp(7 downto 3);
    constant TC4_EXPECTED : unsigned(5 downto 0) := "001001";

    -- test case 5 variables
    variable tc5_a        : unsigned(9 downto 0)  := to_unsigned(1000, 10);
    variable tc5_b        : unsigned(7 downto 0)  := "00001000"; -- 1/16
    variable tc5_temp     : unsigned(17 downto 0) := tc5_a * tc5_b;
    variable tc5_result   : unsigned(10 downto 0) := tc5_temp(17 downto 7);
    constant TC5_EXPECTED : unsigned(10 downto 0) := to_unsigned(62, 11);

    variable tc5_res_full_prec : unsigned(17 downto 0);

  begin
    print("test case 1: signed addition");
    -- your calculation goes here
    assert_eq(tc1_result, TC1_EXPECTED, "signed addition");

    print("test case 2: unsigned division by 8");
    -- your calculation goes here
    assert_eq(tc2_result, TC2_EXPECTED, "unsigned division by 8");

    print("test case 3: unsigned multiplication");
    -- your calculation goes here
    assert_eq(tc3_result, TC3_EXPECTED, "unsigned multiplication");

    print("test case 4: a [u4.3] * (b [u3.1] + c [u4.1]), truncated to u[6.1]");
    -- your calculation goes here
    assert_eq(tc4_result, TC4_EXPECTED, "fixed-point addition and multiplication with truncation");

    print("test case 5: a [u10] * b [u8.7], truncated to get rid of all fractional bits");
    -- your calculation goes here
    assert_eq(tc5_result, TC5_EXPECTED, "fixed-point multiplication with truncation");

    std.env.finish;
  end process test_cases;

end architecture tb;
