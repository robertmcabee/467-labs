Lab 10: Device Trees

## Overview

For this lab, I created a .dtsi file for the DE10 Nano. The workflow is simple:

To compile device tree, navigate to the linux-socfpga, then:

```bash
make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- dtbs
```

Then copy over to the device:

```bash
cp ~/linux-socfpga/arch/arm/boot/dts/intel/socfpga/socfpga_cyclone5_de10nano_led_patterns.dtb /srv/tftp/de10nano/led-patterns/led-patterns.dtb
```

## Deliverables

![](./assets/lab_10.png)

### Questions 

> What is the purpose of a device tree?

The device tree tells linux what hardware it's running on.

