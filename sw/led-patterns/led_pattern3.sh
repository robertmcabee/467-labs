#!/bin/bash
SW_LED_CONTROL="/sys/devices/platform/ff200020.led_patterns/sw_led_control"
BASE_PERIOD="/sys/devices/platform/ff200020.led_patterns/base_period"
LED_REG="/sys/devices/platform/ff200020.led_patterns/led_reg"

echo 0 > $SW_LED_CONTROL

sleep 3

echo 1 > $SW_LED_CONTROL

echo 0x55 > $LED_REG
sleep 0.25
echo 0xaa > $LED_REG
sleep 0.25
echo 0x55 > $LED_REG
sleep 0.25
echo 0xaa > $LED_REG
sleep 0.25
echo 0x55 > $LED_REG
sleep 0.25
echo 0xaa > $LED_REG
sleep 0.25
echo 0x55 > $LED_REG
sleep 0.25
echo 0xaa > $LED_REG
sleep 0.25
echo 0x55 > $LED_REG
sleep 0.25
echo 0xaa > $LED_REG
sleep 0.25

echo 0 > $SW_LED_CONTROL