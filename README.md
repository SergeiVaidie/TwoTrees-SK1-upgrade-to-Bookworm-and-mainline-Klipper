# TwoTrees SK1 • Armbian Bookworm and mainline Klipper

Run Debian 12, Klipper, Moonraker and Fluidd on the TwoTrees SK1 while keeping the original touchscreen. This is an unofficial community upgrade.

**Tested on a physical SK1.** We flashed a second eMMC, installed it in the printer and confirmed that it booted and operated correctly. We also tested the touchscreen, Ethernet and Wi-Fi. The printer reconnected after a restart and let us change the Wi-Fi password and switch networks from the screen.

## Download v1.0-rc2

**[Download the eMMC image (1.88 GB)](https://github.com/SergeiVaidie/TwoTrees-SK1-upgrade-to-Bookworm-and-mainline-Klipper/releases/download/v1.0-rc2/SK1-Armbian-Bookworm-v1.0-rc2.img.gz)** · [SHA256SUMS.txt](https://github.com/SergeiVaidie/TwoTrees-SK1-upgrade-to-Bookworm-and-mainline-Klipper/releases/download/v1.0-rc2/SHA256SUMS.txt) · [Prerelease notes](https://github.com/SergeiVaidie/TwoTrees-SK1-upgrade-to-Bookworm-and-mainline-Klipper/releases/tag/v1.0-rc2)

Save both files in the same folder. The GitHub source ZIP contains the documentation and examples. To flash the printer, use the `.img.gz` download above.

The public rc2 image was packaged after the printer tests. We removed local logs and a firmware backup, disabled direct root SSH login, and verified the filesystem and download checksums. See [what we tested](docs/Validation.md).

## Install on a spare eMMC

1. Read the [installation guide](docs/Installation.md) and [hardware precautions](DISCLAIMER.md). Keep your original module for recovery. Allow 10 GB of free space on your computer and use a spare eMMC with at least 7,818,182,656 bytes.
2. On Linux, open a terminal in the download folder. Run the checksum check first. Decompression starts only if it passes.

   ```sh
   sha256sum -c SHA256SUMS.txt && gzip -dk SK1-Armbian-Bookworm-v1.0-rc2.img.gz
   ```

3. Write the extracted `.img` to the entire spare eMMC with a disk imager. Verify the write, eject the reader and disconnect printer power before installing the module.
4. Start the printer on an isolated network. Follow the [first boot instructions](docs/Installation.md#write-and-connect) to secure access, set the mainboard serial path and check both controllers. Calibrate your printer before printing.

> [!IMPORTANT]
> The initial SSH login is `mks` with password `makerbase`. Change it immediately with `passwd`, then set a different root password with `sudo passwd root`. Review Moonraker access and Obico before joining a shared network.

## Hardware and firmware

| Component | Reference build |
|---|---|
| Linux host | MKSPI / RK3328, unofficial Armbian Bookworm, arm64 |
| Printer software | Mainline Klipper, Moonraker, Fluidd v1.38.2 |
| Mainboard | TwoTrees T1 V1.0, STM32F401xC over USB |
| Toolhead | MKS THR RP2040 over UART, /dev/ttyS0 at 250000 baud |

![SK1 host and controller connections](images/sk1-connections.svg)

[View the mainboard, THR toolhead and debug header pinouts](docs/Pinouts.md)

The eMMC holds the operating system. The STM32 mainboard and RP2040 toolhead each run their own firmware. Installing the image leaves both controllers unchanged. If Klipper reports a firmware mismatch, identify the affected controller before flashing.

## How touchscreen networking works

The original display communicates directly with `wpa_supplicant`. This setup gives the display a dedicated Wi-Fi service on `wlan0`. DHCP runs through `systemd-networkd` on both Wi-Fi and Ethernet (`eth0`). Use the touchscreen to join a network or change the saved connection.

## Guides

| Goal | Guide |
|---|---|
| Check compatibility and plan a rollback | [Installation and commissioning](docs/Installation.md) · [Printable checklist](docs/Installation-Guide.pdf) |
| Keep touchscreen Wi-Fi working after a move | [Network setup and relocation test](docs/Networking.md) |
| Update or recover the STM32 over internal USB | [STM32 DFU instructions](docs/STM32-Recovery.md) |
| Update the separate RP2040 toolhead | [THR quick guide](docs/THR-Firmware.pdf) |
| Print both firmware procedures | [Six-page firmware guide](docs/SK1-Firmware.pdf) |
| Check the board paths and network files | [Configuration examples](configs/README.md) · [Read-only checks](scripts/README.md) |

## Credits and further reading

Two community projects helped us plan the upgrade and retain the original touchscreen.

- [tomsbasement/twotrees-sk1](https://github.com/tomsbasement/twotrees-sk1) documents SK1 hardware upgrades, the toolhead USB header, board photographs and RP2040 flashing.
- [dmgualb/TwoTrees-SK1-Update](https://github.com/dmgualb/TwoTrees-SK1-Update) explains the Armbian upgrade, backup of factory files and retention of the stock display. Its example uses Debian Trixie. This project documents Bookworm.

Thanks to the [Armbian](https://www.armbian.com/), [Klipper](https://www.klipper3d.org/), [Moonraker](https://moonraker.readthedocs.io/) and [Fluidd](https://docs.fluidd.xyz/) projects and the SK1 community.

[Changes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Component sources and licensing](LICENSES/README.md) · [Safety and scope](DISCLAIMER.md)

## Reuse and contributions

You can use and fork the original project files under the [MIT license](LICENSE). Third-party components in the image keep their own licenses. To propose a change, open a pull request for owner review.
