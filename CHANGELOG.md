# Changes

## v1.0-rc2 • Public PA0 candidate

- Removed the local STM32 flash dump and Git reflogs from the distribution copy. Direct root SSH login is disabled. The mks login is unchanged.
- Checked the Wi-Fi placeholder, empty job and log directories, PA0 input and filesystem integrity. Klipper calibration samples and upstream tests remain in the source tree.
- Retained manual MCU serial setup. The new image still needs first-boot and hardware validation on a PA0 printer.

## v1.0-rc1 • Bookworm reference build

- Documented the MKSPI host, original touchscreen, mainline Klipper, Moonraker and Fluidd setup.
- Recorded the dedicated wlan0 service and Ethernet-first DHCP configuration used for network relocation tests.
- Distinguished the original PA0 wiring from the repaired PA1 test printer.
- Added separate STM32 factory DFU and RP2040 toolhead procedures, an offline verification checklist and example network files.

See the [validation log](docs/Validation.md) for the limits of the hardware results.
