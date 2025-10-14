# Lab 7: System Console and devmem

## Overview

For this lab, I added a JTAG to Avalon Master Bridge component to my LED Patterns project. This enables register access via System Console and devmem.c (via ssh).

## Questions 

1. What hex value did you write to base_period to have a 0.125 second base period?

0x10

2. What hex value did you write to base_period to have a 0.5625 second base period?

0x48

3. In your own words, summarize the devmem.c program given in this lab.

This program allows reading and writing to the FPGA's memory. It uses `mmap` to access physical memory. It also has logic to align operations to the start of the memory page.

4. What was the most confusing part of devmem.c?

The page alignment logic.
