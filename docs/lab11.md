# Lab 11: Platform device driver

## Overview

For this lab, I created a new `/linux/led_patterns.c` file that compiles to a .ko format. Once loaded, it allows r/w access via `/sys/devices/`.

## Deliverables

**[Demo Video 1](https://youtube.com/shorts/CNc65XR8qp0)**

**[Demo Video 2](https://youtu.be/5U0sPcPaVdk)**

**[Demo Video 3](https://youtube.com/shorts/BEy2g9PGsoA)**

### Questions 

> What is the purpose of the platform bus?

The platform bus enables r/w access to our custom hardware component.

> Why is the device driver’s compatible property important?

It matches the node in the device tree to the corresponding driver.

> What is the probe function’s purpose?

`probe` runs when the hardware is initalized, handles set-up.

> How does your driver know what memory addresses are associated with your device?

It gets it from the device tree.

> What are the two ways we can write to our device’s registers? In other words, what subsystems do we use to write to our registers?

We can write plain text via /sys/devices/ or using C with `file = fopen("/dev/led_patterns" , "rb+" );`

> What is the purpose of our struct led_patterns_dev state container?

The state container is a struct that contains the state of our device.