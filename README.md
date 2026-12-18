# TwoTrees SK1 • Armbian Bookworm and mainline Klipper

An unofficial upgrade guide for SK1 owners who want to run Debian 12, Klipper, Moonraker and Fluidd while keeping the original Makerbase touchscreen.

## Download the PA0 eMMC image

**[Open GitHub Releases](https://github.com/SergeiVaidie/TwoTrees-SK1-upgrade-to-Bookworm-and-mainline-Klipper/releases)** · [Installation guide](docs/Installation.md) · [Firmware guide](docs/SK1-Firmware.pdf)

Choose the **v1.0-rc2** prerelease for a factory PA0 bed thermistor. Under Assets download `SK1-Armbian-Bookworm-PA0-v1.0-rc2.img.gz` and `SHA256SUMS.txt`. The source-code ZIP contains only the project files. Allow at least 10 GB free on your computer and use a spare eMMC of at least 7,818,182,656 bytes.

> [!WARNING]
> The PA0 candidate has passed offline checks only. Verify your sensor socket before using it. Start on an isolated LAN. The initial login is **mks** with password **makerbase**. Change it immediately with `passwd`, then change the root password with `sudo passwd root`. Direct root SSH login is disabled in rc2. Review Moonraker access and Obico before joining a shared network.

1. Verify and decompress the download on Linux in the directory containing both release assets.

   ```sh
   sha256sum -c SHA256SUMS.txt
   gzip -dk SK1-Armbian-Bookworm-PA0-v1.0-rc2.img.gz
   ```

2. Stop on any error. Write the extracted `.img` to the **entire spare eMMC** with a disk imager and readback verification. Keep the original module for recovery.
3. Follow the [first boot steps](docs/Installation.md) to set your own MCU serial path, check cabling and calibrate your printer. Never start a print with another printer’s calibration.

## Where to start

| Goal | Guide |
|---|---|
| Check compatibility and plan a rollback | [Installation and commissioning](docs/Installation.md) · [Printable checklist](docs/Installation-Guide.pdf) |
| Keep touchscreen Wi-Fi working after a move | [Network setup and relocation test](docs/Networking.md) |
| Update or recover the STM32 over internal USB | [STM32 DFU instructions](docs/STM32-Recovery.md) |
| Update the separate RP2040 toolhead | [THR quick guide](docs/THR-Firmware.pdf) |
| Take both firmware procedures to the bench | [Six-page firmware guide](docs/SK1-Firmware.pdf) |
| Check the board paths and network files | [Configuration examples](configs/README.md) · [Read-only checks](scripts/README.md) |

![SK1 host and controller connections](images/sk1-connections.svg)

The eMMC holds the host operating system. The STM32 mainboard and RP2040 toolhead each run separate firmware. Replacing the eMMC leaves both controllers unchanged. Identify which controller needs attention before flashing.

## What changed

On the reference printer, Wi-Fi worked at the workshop but the display could not reliably join another network after a move. The display client talks directly to wpa_supplicant. The revised setup gives it a dedicated wlan0 instance and uses systemd-networkd for DHCP on both wlan0 and eth0. The touchscreen can save a network, reconnect after a reboot and select a different access point.

| Component | Reference build |
|---|---|
| Linux host | MKSPI / RK3328, unofficial Armbian Bookworm, arm64 |
| Printer software | Mainline Klipper, Moonraker, Fluidd v1.38.2 |
| Mainboard | TwoTrees T1 V1.0, STM32F401xC over USB |
| Toolhead | MKS THR RP2040 over UART, /dev/ttyS0 at 250000 baud |
| Bed thermistor | PA0 on standard wiring. The repaired test unit uses PA1. |

**Validation status.** The repaired PA1 printer passed touchscreen, Wi-Fi switching, reboot and Ethernet tests. The PA0 candidate passed offline checks only. The separate STM32 recovery report still needs a confirmed byte comparison and successful controller initialization. See the [test checklist](docs/Validation.md).

## Credits and further reading

Two community projects informed this work. Both are worth reading before opening the printer.

- [tomsbasement/twotrees-sk1](https://github.com/tomsbasement/twotrees-sk1) documents SK1 hardware upgrades, the toolhead USB header, board photographs and RP2040 flashing.
- [dmgualb/TwoTrees-SK1-Update](https://github.com/dmgualb/TwoTrees-SK1-Update) explains the Armbian upgrade, backup of factory files and retention of the stock display. Its example uses Debian Trixie. This project documents Bookworm.

Thanks to the [Armbian](https://www.armbian.com/), [Klipper](https://www.klipper3d.org/), [Moonraker](https://moonraker.readthedocs.io/) and [Fluidd](https://docs.fluidd.xyz/) projects and the SK1 community.

[Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Component sources and licensing](LICENSES/README.md) · [Safety and scope](DISCLAIMER.md)

## Reuse and contributions

Forks and improvements are welcome. [MIT](LICENSE) covers our original files. Third-party components in the disk image keep their own licenses. Send changes through a pull request for owner review.
