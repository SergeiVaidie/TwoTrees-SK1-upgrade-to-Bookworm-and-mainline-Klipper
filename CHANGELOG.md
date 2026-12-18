# Changes

## v1.0-rc2.1 • Touchscreen calibration

- Turn off nozzle heating when input shaper calibration starts to avoid the MKS_THR “Timer too close” shutdown seen on the SK1. [Update an existing installation in Fluidd](docs/Shaper-Calibration.md).

## v1.0-rc2 • Public prerelease

- Removed the local STM32 flash dump and Git reflogs from the distribution copy. Direct root SSH login is disabled. The mks login is unchanged.
- Checked the Wi-Fi placeholder, empty job and log directories, and filesystem integrity. Klipper calibration samples and upstream tests remain in the source tree.
- Kept manual MCU serial setup. The hardware tests below preceded final rc2 packaging.

## v1.0-rc1 • Bookworm reference build

- Verified startup and operation on a physical SK1 using a second flashed eMMC. Tested the original touchscreen, Wi-Fi reconnection, switching networks and Ethernet.
- Recorded the dedicated wlan0 service and Ethernet-first DHCP configuration used for network relocation tests.
- Added separate STM32 factory DFU and RP2040 toolhead procedures, a commissioning checklist and example network files.

See the [validation log](docs/Validation.md) for the full results.
