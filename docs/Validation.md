# What we tested on the TwoTrees SK1

We tested the Bookworm upgrade on a physical SK1, including a second eMMC flashed from the reference image. The table separates those printer tests from the checks performed when packaging the downloads.

| Test | Result |
|---|---|
| Second eMMC | Full readback matched the source image. The SK1 booted from the card and operated normally. |
| Original touchscreen | Joined Wi-Fi with Ethernet disconnected, changed the password and switched to another network. |
| Restart | The printer reconnected automatically to its saved Wi-Fi network. |
| Ethernet | Wired access worked. Ethernet and Wi-Fi received IP addresses at the same time. |
| Public rc2 package | The filesystem passed its integrity check. The decompressed image matched the build hash. The uploaded image and checksum file matched their local copies. |
| Input shaper macro | On a physical SK1, the nozzle target dropped from 140 °C to 0 °C. Both axes completed from the touchscreen. Klipper saved the results and reloaded them after restarting. |
| Public rc2.1 package | The filesystem passed its integrity check. The decompressed image matched the build byte for byte. The packaged image has not had a separate boot test. |

## Separate controller recovery tests

The [STM32 DFU procedure](STM32-Recovery.md) covers recovery as well as normal updates. The recovery session confirmed ROM detection, flash layout, the direct-boot build and readback of the firmware length. The final byte comparison and return to normal USB operation were not recorded in that session. The backup restore commands were tested with simulated files.

## Checks for your printer

- [ ] Confirm the board revision, display version, bootloader layout and wiring.
- [ ] Verify the disk image, spare eMMC and recovery copy. Retain your own calibration.
- [ ] Check first-boot identity, replace passwords and review LAN trust and remote access.
- [ ] Check touchscreen, Fluidd and the [network relocation sequence](Networking.md).
- [ ] Verify both controllers identify themselves in the current Klipper log.
- [ ] Verify cold temperatures, emergency stop and the remaining [Klipper configuration checks](https://www.klipper3d.org/Config_checks.html).
- [ ] Calibrate the probe, Z offset, bed mesh, PID and input shaper. Supervise the first print.
- [ ] Record image version and results without credentials, serial numbers or customer data.
