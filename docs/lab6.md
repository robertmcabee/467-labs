# Lab 6: Platform Designer

## System Architecture

For this lab I changed the hardcoded `sw_led_control`, `base_period` and `led_reg` to memory-mapped registers using the Avalon protocol.

![Diagram](./assets/lab_6_diagram.png)

## Register Map

The HPS memory space starts at `0xff200000`. The registers are located as follows:
```
0xff200000 : sw_led_control
0xff200004 : base_period
0xff200008 : led_reg
```
## Questions 

> How did you connect these registers to the ARM CPUs in the HPS?

Using the Avalon protocol. The memory mapped interface is prefixed with `avs_` for compatibility with Quartus Platform Designer.

![Component](./assets/lab_6_1.png)

> What is the base address of your component in your Platform Designer System?

0x00000000.
