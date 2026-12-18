# Installation and first boot

Read the [hardware precautions](../DISCLAIMER.md) first. The [printable guide](Installation-Guide.pdf) covers a PA0 Bookworm candidate for the RK3328 MKSPI host. Check your board and existing firmware before choosing a procedure.

## Before removing the original card

Keep the original eMMC as your rollback option. Save your own printer.cfg, MCU_ID.cfg, MKS_THR.cfg, custom macros, display files and calibration separately. Record the controller firmware versions and whether the STM32 boots directly or uses a secondary loader.

The candidate targets a spare eMMC with at least 7,818,182,656 bytes. Confirm the bed sensor is wired to PA0. A PA1 repair needs a different sensor setting. Never infer wiring from a filename alone.

## Write and connect

1. Download the .img.gz and SHA256SUMS.txt from [GitHub Releases](https://github.com/SergeiVaidie/TwoTrees-SK1-upgrade-to-Bookworm-and-mainline-Klipper/releases). Verify the compressed file, decompress it, and verify the raw image as shown in the printable guide.
2. Write the extracted image to the entire spare eMMC using a disk imager with verification. Check the destination twice. This erases the selected device.
3. Eject the reader. With the printer unplugged, install the spare module. Start on an isolated Ethernet network and find the DHCP address on the display or router.
4. Log in locally over SSH as `mks` with the initial password `makerbase`. Run `passwd` and `sudo passwd root` to set two distinct passwords. Direct root SSH is disabled in rc2. Review root SSH access, [Moonraker authorization](https://moonraker.readthedocs.io/en/latest/configuration/#authorization) and any remote services before moving to a shared network. The reference setup enables Moonraker-Obico. Disable it if unused.
5. The default Wi-Fi country is RS. Before using the radio outside Serbia, edit the country line in `/etc/wpa_supplicant/wpa_supplicant-wlan0.conf` over Ethernet, then reboot. See [networking](Networking.md).

## Controller checks

Open Fluidd using the printer’s local IP. In an SSH session run `ls -l /dev/serial/by-id/`. Use the exact STM32 path in the existing `~/printer_data/config/MCU_ID.cfg`. The reference toolhead uses `/dev/ttyS0`. See [example settings](../configs/README.md).

If Klipper reports a protocol mismatch, identify the affected board and check its firmware before changing anything. For a direct-boot STM32F401xC see [USB DFU](STM32-Recovery.md). For a stock RP2040 see [THR firmware](THR-Firmware.pdf). A working controller does not need to be flashed just because the eMMC changed.

Finish the [acceptance checklist](Validation.md) before printing. To roll back, shut down cleanly, unplug power and refit the original eMMC. Separately updated MCUs may require compatible firmware.
