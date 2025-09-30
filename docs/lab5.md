# Lab 5: Signal Tap

## Overview

For this lab I used Quartus' signal tap feature to get a waveform of my [lab 4](./lab4.md) project running on the DE10 Nano.

## Deliverables


### Screenshots

![waveform](./assets/lab_5_1.png)

![sample depth](./assets/lab_5_2.png)

### Questions 

> How much FPGA on-chip memory was required to monitor signals?

The RAM report says:

`sld_signaltap:auto_signaltap_0|sld_signaltap_impl:sld_signaltap_body|sld_signaltap_implb:sld_signaltap_body|altsyncram:\stp_non_zero_ram_gen:stp_buffer_ram|altsyncram_mb84:auto_generated|ALTSYNCRAM	AUTO	Simple Dual Port	256	14	256	14	3584	None`

So it looks like 3584 bits (256*14).

