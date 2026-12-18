# TwoTrees SK1 • STM32 firmware update and recovery

## 1. Put the mainboard in USB update mode

Use this guide to update Klipper on the mainboard or recover it when its normal USB connection disappears. The printer’s Linux computer does the flashing. You do not need to remove the eMMC or connect a second USB cable.

**Check the board first.** These steps are for the TwoTrees T1 V1.0 with an STM32F401xC, 256 KiB of flash and Klipper set to “No bootloader”. If your board uses a separate bootloader for microSD updates or you are unsure, stop before writing.

For the RP2040 toolhead, use the separate THR guide on page 6 of [the firmware PDF](SK1-Firmware.pdf). Leave its cable and firmware alone during this procedure.

### Connect to the printer

Finish any print, switch off the heaters and let the printer cool. Open an SSH session as `mks`. Keep the same terminal open through step 4. Run one command at a time and stop if a command fails.

```bash
sudo systemctl stop klipper
dfu-util --version
```

If the tools are missing, install them on the printer. The reference build uses dfu-util 0.11.

```bash
sudo apt update
sudo apt install dfu-util usbutils binutils-arm-none-eabi
```

### Enter DFU mode

[Locate BOOT0 and RESET on the mainboard diagram](Pinouts.md#t1-v10-mainboard).

On the SK1 mainboard, look for **BOOT0**. You’ll see two exposed contacts where a button would fit.

**Use STM32 RESET. H-RST restarts the Linux computer.** Stay clear of exposed mains wiring. Stop if you cannot safely reach and identify both contacts.

1. Short the two **BOOT0** contacts together. Avoid touching nearby pads.
2. Keep the contacts shorted while you press and release **STM32 RESET**.
3. Remove the short from **BOOT0**. Leave the Linux computer running.

### Check that the board is ready

```bash
lsusb -d 0483:df11
sudo dfu-util -l
```

Look for `0483:df11 STM32 BOOTLOADER`. This is the STM32’s built-in update mode, called DFU. The normal Klipper serial port disappears while DFU is active. If no STM32 appears, see step 5.

## 2. Back up the current firmware

### Find your board’s serial number

In the output of `sudo dfu-util -l`, find the line with `0483:df11`, `alt=0` and this flash layout.

```text
@Internal Flash /0x08000000/04*016Kg,01*064Kg,01*128Kg
```

Copy the characters between the quotes after `serial=` on that line. In every command below, replace `YOUR_SERIAL` with those characters. The serial is different on each printer.

**Stop if the layout differs or you cannot identify the board.** Disconnect any unrelated DFU devices before proceeding.

### Save a copy before changing anything

These commands create a new folder in your home directory. Write down the path printed by `pwd` so you can find the backup later.

```bash
cd ~
mkdir -p ~/sk1-backups
cd "$(mktemp -d ~/sk1-backups/backup.XXXXXXXX)"
pwd
```

Read all 256 KiB of internal flash. This saves what is on the board now, even if it is faulty. Keep any earlier working backup.

```bash
sudo dfu-util -d 0483:df11 -S YOUR_SERIAL -a 0 -s 0x08000000:262144 -U stm32-full.bin
```

### Check the backup

```bash
sudo chown mks stm32-full.bin
stat -c '%s bytes' stm32-full.bin
```

The result must be **262144 bytes**. If it matches, create and check the checksum.

```bash
sudo sha256sum stm32-full.bin > stm32-full.bin.sha256
sudo sha256sum -c stm32-full.bin.sha256
```

Expect `stm32-full.bin: OK`. Save both files off the printer. For a normal update, continue to step 3. To restore an older working backup, go to step 5.

**If the read fails, stop.** Do not disable read protection, erase the chip or change its option bytes.

## 3. Build the new firmware

### Open Klipper’s configuration menu

Build from the version of Klipper already installed on the printer. If you also build firmware for the toolhead, make sure the menu is set for the STM32.

```bash
cd ~/klipper
make menuconfig
```

| Menu item | Select |
|---|---|
| Extra low-level configuration options | Enabled |
| Micro-controller architecture | STMicroelectronics STM32 |
| Processor model | STM32F401 |
| Bootloader offset | No bootloader |
| Clock reference | 8 MHz crystal |
| Communication interface | USB on PA11/PA12 |

Press **Q** and save when prompted.

### Compile and check the result

```bash
make clean
make -j4
ls -lh out/klipper.bin
arm-none-eabi-objdump -h out/klipper.elf
```

Look for the row named `.text`. Both address columns, VMA and LMA, must show `08000000`. The Size column can differ.

```text
Idx Name    Size       VMA        LMA
  0 .text   0000b48a   08000000   08000000
```

**If either address differs, do not flash.** Return to the menu, select No bootloader, save and rebuild.

### Why the address matters

The tested board starts Klipper at `0x08000000`. Choosing a bootloader offset moves the expected start of Klipper. It does not install a bootloader. A mismatch can make the board disappear from normal USB detection.

| If you see | Check this menu setting |
|---|---|
| 08000000 | No bootloader, correct for this guide |
| 08008000 | 32 KiB offset, stop and rebuild |
| 0800C000 | 48 KiB offset, stop and rebuild |

## 4. Write, compare and restart

### 4.1 Check the target

```bash
cd ~/klipper
sudo dfu-util -l
```

Confirm the serial from step 2 and the `alt=0` internal flash entry. Replace `YOUR_SERIAL` in both commands below. Keep power connected until verification finishes.

**This write replaces firmware at 0x08000000 and can erase a separate bootloader.** Continue only with a verified backup and the step 3 address check.

### 4.2 Flash the new firmware

```bash
sudo dfu-util -d 0483:df11 -S YOUR_SERIAL -a 0 -s 0x08000000 -D out/klipper.bin
```

Wait for the download to finish without errors. Leave the board in DFU mode. Do not reset it yet.

### 4.3 Read it back and compare

The first command measures your actual firmware file. The second reads that many bytes from the STM32.

```bash
size=$(stat -c %s out/klipper.bin)
sudo dfu-util -d 0483:df11 -S YOUR_SERIAL -a 0 -s "0x08000000:$size" -U out/readback.bin
sudo cmp out/klipper.bin out/readback.bin && echo "Flash verified"
```

**Reset only if you see “Flash verified”.** If you see an error or the files differ, stop and check step 5.

### 4.4 Restart the board

Make sure the BOOT0 contacts are no longer shorted. Briefly press STM32 RESET. Wait a few seconds, then check USB.

```bash
lsusb -d 1d50:614e
ls -l /dev/serial/by-id/
```

Find the entry containing `Klipper_stm32f401xc`. If the path differs from the one in `~/printer_data/config/MCU_ID.cfg`, update the `serial` line under `[mcu]` and save.

```bash
sudo systemctl restart klipper
sudo systemctl status klipper --no-pager
```

Open Fluidd. Confirm the printer is Ready and both cold temperatures look reasonable before enabling any heater. If it is Ready, you are finished.

## 5. Troubleshoot or restore a backup

### If something went wrong

| What you see | What to check |
|---|---|
| STM32 missing from lsusb | Check power and internal USB. Repeat step 1. |
| 0483:df11 | The board is in DFU mode, ready for a firmware transfer. |
| Still in DFU after reset | Remove any short across BOOT0, then tap STM32 RESET. |
| No USB after flashing | Recheck the start address, 8 MHz crystal and PA11/PA12. |
| Files differ | Stop. Check power, serial number and file size. Read again. |
| USB present, Klipper offline | Check the actual USB path in MCU_ID.cfg and the log below. |
| MKS_THR timeout | Check the toolhead cable and /dev/ttyS0 at 250000 baud. |
| Read protection | Stop. Do not unlock or erase the chip. |

```bash
tail -n 50 ~/printer_data/logs/klippy.log
```

### Restore only if you need to go back

**This overwrites all 256 KiB.** Use a known-good backup from this exact board. If you already verified the new firmware and the printer works, skip this section.

Repeat steps 1 and 2 to enter DFU and save the current state. Then open the folder containing your earlier working backup. Replace `backup.XXXXXXXX` with the actual folder name you recorded.

```bash
cd ~/sk1-backups/backup.XXXXXXXX
stat -c '%s bytes' stm32-full.bin
sudo sha256sum -c stm32-full.bin.sha256
```

Stop unless you see **262144 bytes** and **OK**. Replace `YOUR_SERIAL` with the current board’s DFU serial. Write the backup, read it back and compare.

```bash
sudo dfu-util -d 0483:df11 -S YOUR_SERIAL -a 0 -s 0x08000000 -D stm32-full.bin
sudo dfu-util -d 0483:df11 -S YOUR_SERIAL -a 0 -s 0x08000000:262144 -U restored.bin
sudo cmp stm32-full.bin restored.bin && echo "Restore verified"
```

After “Restore verified”, follow step 4.4. The original firmware may require its matching Linux software.

### What the options mean

`-U` reads from the board. `-D` writes to it. `-S` selects the board by serial number. `-a 0` selects internal flash on the verified board.

- [Klipper installation](https://www.klipper3d.org/Installation.html)
- [Klipper bootloaders](https://www.klipper3d.org/Bootloaders.html)
- [dfu-util manual](https://dfu-util.sourceforge.net/dfu-util.1.html)
- [ST AN2606](https://www.st.com/resource/en/application_note/an2606-stm32-microcontroller-system-memory-boot-mode-stmicroelectronics.pdf)
