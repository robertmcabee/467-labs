# C LED Patterns

led_patterns.c takes hex values paired with a time in ms and writes it to the DE10 Nano registers so that the values are displayed on the LEDs for the specified time.

## Usage

To use a file, use the -f flag and provide the name of the file:

```bash
sudo ./led_patterns -f patterns.txt
```

The patterns text file will
have a pattern and time on each row, e.g.:

```
0x00,200
0x01,200
0x02,200
0x03,200
0x04,200
```

Otherwise, provide one or more patterns with a -p flag:

```bash
sudo ./led_patterns -p 0x00,200 -p 0x0f,200 -p 0xff,200
```

Run the program with the -v flag for verbose termial output. Running with no arguments will print instructions.

## Building

The program consists of a single .c file. 

```bash
arm-linux-gnueabihf-gcc -o led_patterns ./led_patterns.c
```

## Register Map

The HPS memory space starts at `0xff200000`. The registers are located as follows:
```
0xff200000 : sw_led_control
0xff200004 : base_period
0xff200008 : led_reg
```
