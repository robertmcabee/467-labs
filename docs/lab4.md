# Lab 4: LED patterns 

## Demo

**[Demo Video](https://youtu.be/TNsYsSZKuog)**

## Overview

This has the following requirements:

#### Hardware/software control switch

The `sw_led_control` signal is used to switch between hardware and software control of the LEDs. If `sw_led_control` is true, led_reg needs to be displayed on the LEDs. If `sw_led_control` is false, the LEDs show the LED patterns output by the LED pattern state machine.

#### State Machine

**Requirement 1**: `led[7]` always blinks at 1×`base_period` seconds regardless of what the state machine is doing. This will allow you to verify that your base period is set correctly.

**Requirement 2**: The state machine needs to have states for the 5 LED patterns described below. When the state machine is in the noted state, you need to implement the described LED pattern. Note that these run at different rates.

Pattern 0: `led[6:0]` show one lit LED shifting right at 1/2 ∗ `base_period` seconds (circular right shifting). This is the default reset/power-up state.

Pattern 1: `led[6:0]` show two lit LEDs, side-by-side, shifting left at 1/4 ∗ `base_period` seconds (circular left shifting).

Pattern 2: `led[6:0]` show the output of a 7-bit up counter running at 2 ∗ `base_period` seconds (counter wraps).

Pattern 3: `led[6:0]` show the output of a 7-bit down counter running at 1/8 ∗ `base_period` seconds (counter wraps).

Pattern 4: User defined pattern. `led[6:0]` blinks on and off every 4 * `base_period` seconds.

**Requirement 3**: State transitions. The following sequence needs to happen each time the push but
ton is pressed:

Step 1: The binary code of the switches is displayed on `led[6:0]` for 1 second. There
are no LED patterns shown during this time.

Step 2: The next state is determined by the binary code of the switches (`SW`). If the switches specify a next state of 5 or greater, the next state is ignored and the current state is kept (the switch value is still displayed for 1 second even if it is 5 or greater).

Step 3: The next state implements the functionality from the pattern descriptions above and stays in this state until the switches are changed and the push button is pressed again.

## System Architecture

![Diagram](./assets/lab_4_diagram.png)

[clock_generator.vhd](../hdl/clock-generator/clock_generator.vhd) is at its core a 6 bit counter, with individual bits sent out as clock signals. `clk_0` is the fastest needed clock and is set at every 1/8 * base_period seconds. To attain this speed, the number of 20ns cycles for `clk_0` cycle is 

> base_period * clk per second * scaled to 7 fractional bits * 1/8

This can be simplified to `cnt_limit <= to_integer(base_period) * 48828;`

```vhdl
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
```

[clock_generator_tb.vhd](../hdl/clock-generator/clock_generator_tb.vhd)

![waveform](./assets/lab_4_0.png)

Here we see it run with a `base_period` of 0b00000001. The expected time for `clk_0` to transition is 976,562.5 ms (2^-7 * 1 second * 1/8). This should occur every 48828.125 cycles with a 50MHz clock.

---

The led pattern modules are all simple processes that that a clock and modify their state. For example: [pattern_0.vhd](../hdl/led-patterns/pattern_0.vhd)

```vhdl
signal led_state : unsigned(6 downto 0) := "0000000";

begin

next_pattern : process( clk )
begin
    if rising_edge(clk) then
        led_state <= led_state + 1;
    end if ;
end process next_pattern; 

led <= std_logic_vector(led_state);
```

These are all tested by [pattern_tb.vhd](../hdl/led-patterns/pattern_tb.vhd)

![waveform](./assets/lab_4_1.png)

![waveform](./assets/lab_4_2.png)

![waveform](./assets/lab_4_3.png)

![waveform](./assets/lab_4_4.png)

![waveform](./assets/lab_4_5.png)

---

Aync conditioner: see [hw8.md](./hw8.md)

---

[led_patterns.vhd](../hdl/led-patterns/led_patterns.vhd) handles the state transitions and I/O. It also intstatiates and coordinates signals accross the subcomponents. The state machine passes a pattern through to `led[6:0]` and uses a [timed counter](../hdl/timed-counter/timed_counter.vhd) to wait for one second.

---

## Implementation Details

- I used a three state machine to handle state logic. I kept the pattern generators as separate components.

- I used a `base_period` of 0.5, except for the testbench, where I used 1/128.

- My pattern blinks on and off every blinks on and off every 4 * `base_period` seconds.


```vhdl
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
```