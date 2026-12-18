# SK1 board pinouts

Select a diagram to open it at full size. Match the board revision and connector orientation to your printer before using the labels.

## T1 V1.0 mainboard

Along the bottom edge, look for **H-RST**, **RESET** and **BOOT0** from left to right. On the tested SK1, BOOT0 is a pair of exposed contacts. See [Enter DFU mode](STM32-Recovery.md#enter-dfu-mode) for the sequence.

> **Check the chip marking before flashing.** The drawing labels the MCU as F402RCT6. The [recovery guide](STM32-Recovery.md) covers the STM32F401xC tested on our SK1. Use the drawing to locate connectors, and confirm the chip on your own board before choosing firmware.

[![Two Trees T1 V1.0 mainboard with eMMC, motor drivers, reset controls and THR connector](../images/pinouts/t1-mainboard.webp)](../images/pinouts/t1-mainboard.webp)

## T1 THR V1.0 toolhead

The four-pin connector marked **J2** is at the top right. The USB pads are at the bottom left. See the [THR firmware guide](THR-Firmware.pdf).

[![T1 THR V1.0 toolhead with J2, USB, extruder motor, fan, thermistor and heater labels](../images/pinouts/t1-thr.webp)](../images/pinouts/t1-thr.webp)

## THR connector and nearby debug header

This close-up shows the lower-right corner of the **mainboard**. The four contacts on the left are for the THR cable. The six pads on the right are a separate debug header. The red arrow points to its square pad.

[![Four THR contacts beside a six-pad debug header marked GND, RST, CLK, 3V3 and DIO](../images/pinouts/thr-and-debug-headers.webp)](../images/pinouts/thr-and-debug-headers.webp)

These third-party diagrams are separate from the project’s [MIT-licensed material](../LICENSES/README.md).
