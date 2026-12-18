# TwoTrees SK1 • STM32 DFU firmware update and recovery

## 1. Identify the board and enter DFU

Use this procedure for a normal Klipper update or when the mainboard disappears from USB after a bad flash. It applies to the confirmed direct-boot TwoTrees T1 V1.0, a customized MKS SKIPR Mini with STM32F401xC, 256 KiB flash, 8 MHz crystal and internal USB on PA11/PA12. Check the revision, MCU marking and existing boot scheme before proceeding.

**Stop if the boot scheme is unknown.** The STM32 factory loader lives in system memory. A separate microSD or other flash-resident loader can occupy the beginning of internal flash. A write at 0x08000000 can destroy that loader. Selecting an offset changes the application link address and does not install a loader.

| Klipper selection | Application address |
|---|---|
| No bootloader • this guide | 0x08000000 |
| 32 KiB offset | 0x08008000 |
| 48 KiB offset | 0x0800C000 |

The reported USB loss followed a 32 KiB build. An address mismatch is plausible but unconfirmed. Leave the Device Tree, eMMC image and THR firmware alone. The MKS THR V1.2 uses a separate RP2040 procedure.

### Prepare the integrated Linux host

SSH to the RK3328 Armbian host as `mks`. Run `bash` and keep that shell open throughout. Run one block at a time. Stop on errors. Use stable power, an idle printer and cold, disabled heaters. Never reach near exposed mains or bridge pins. Use only positively identified, safely accessible controls.

```bash
cd ~/klipper
dfu-util --version
```

The reference setup uses dfu-util 0.11 and an existing Klipper toolchain. Install missing utilities only if needed.

```bash
sudo apt update
sudo apt install dfu-util usbutils binutils-arm-none-eabi
```

```bash
sudo systemctl stop klipper
```

### Use BOOT0 and STM32 RESET

Hold BOOT0, briefly press and release STM32 RESET, then release BOOT0. Keep Linux running. H-RST resets the host. Do not press it. Optionally watch `sudo dmesg -wH` in another SSH window.

```bash
lsusb
sudo dfu-util -l
```

Expect `0483:df11` (STM32 BOOTLOADER). If absent, skip to troubleshooting. A missing Klipper serial port is normal while DFU is active.

## 2. Select the MCU and preserve flash

Find the line for `0483:df11`, alternate 0, in the listing. Check the entire internal flash layout. It must match these four 16 KiB sectors, one 64 KiB sector and one 128 KiB sector.

```text
@Internal Flash /0x08000000/04*016Kg,01*064Kg,01*128Kg
```

Copy only the value inside `serial="..."` from that line. This is the DFU serial of the connected board. It differs from the Klipper device path. Never reuse a sample serial. Disconnect unrelated DFU boards first. If the target is ambiguous or the layout differs, stop.

```bash
read -r -p "DFU serial from alt=0: " DFU
dfu() {
  sudo dfu-util -d ,0483:df11 -S "${DFU:?Missing DFU serial}" -a 0 "$@"
}
dfu -l
```

Confirm the selected board again. The leading comma restricts matching to DFU mode.

| Option | Meaning from the host |
|---|---|
| -S | Select this board by its DFU serial |
| -a 0 | Select verified internal flash |
| -U | Read from MCU into a file |
| -D | Write a file to the MCU |
| -s | Set the flash address and optional read length |

### Read all 262144 bytes before writing

Use a new private directory for every attempt. Keep the printed path. The file records the current state, which might already be broken.

```bash
umask 077
work=$(mktemp -d "$HOME/sk1-dfu.XXXXXXXX")
cd "${work:?No backup directory}"
pwd
dfu -s 0x08000000:262144 -U stm32-full.bin &&
  sudo chown "$(id -u):$(id -g)" stm32-full.bin
stat -c '%s bytes' stm32-full.bin
test "$(stat -c %s stm32-full.bin)" = 262144 &&
  sha256sum stm32-full.bin > stm32-full.bin.sha256 &&
  sha256sum -c stm32-full.bin.sha256
```

**Require 262144 bytes and OK.** Preserve the binary and checksum off the printer with its board identity. A checksum confirms file integrity only. If the read fails or protection is reported, stop. Do not unprotect, mass erase or change option bytes.

For a normal update continue to section 3. To restore a previously proven backup instead, go directly to section 5 after saving the current state.

## 3. Build and inspect direct-boot Klipper

Use the installed Klipper revision so the host and MCU builds match. Preserve any existing build profile. The PA0 image also includes `~/klipper-kconfigs/mcu.config` as a reference. Never use the THR profile for the STM32.

```bash
cd ~/klipper
if test -f .config; then cp .config "$work/previous.config"; fi
make menuconfig
```

| Menu item | Selection |
|---|---|
| Extra low-level options | Enabled |
| Architecture and processor | STMicroelectronics STM32 / STM32F401 |
| Bootloader offset | No bootloader |
| Clock reference | 8 MHz crystal |
| Communication | USB on PA11/PA12 |

Save and exit. Inspect the generated settings before compiling.

```bash
grep -E '^CONFIG_.*(MCU=|FLASH|USB|CLOCK_REF)' .config
```

Check these values. The leading zero in 0x08000000 is optional.

```text
CONFIG_MCU="stm32f401xc"
CONFIG_FLASH_SIZE=0x40000
CONFIG_FLASH_BOOT_ADDRESS=0x8000000
CONFIG_FLASH_APPLICATION_ADDRESS=0x8000000
CONFIG_STM32_FLASH_START_0000=y
CONFIG_CLOCK_REF_FREQ=8000000
CONFIG_STM32_USB_PA11_PA12=y
CONFIG_USBSERIAL=y
```

### Check the binary and ELF together

```bash
make clean && make -j4
ls -lh out/klipper.bin
arm-none-eabi-objdump -h out/klipper.elf
bin="$HOME/klipper/out/klipper.bin"
n=$(stat -c %s "$bin")
printf 'Binary length: %s bytes\n' "$n"
```

**Do not write unless .text has VMA and LMA 08000000.** Check that the binary is nonempty and fits 262144 bytes. A previous build was 46272 bytes. The size can change. A .data runtime address in RAM is expected. Do not use the .data address for flashing.

## 4. Write, compare and restart

**Destructive write.** This replaces application flash beginning at 0x08000000, including any secondary loader there. Confirm direct boot, the correct target, a saved full backup and the ELF checks first. Keep power stable. Use the same Bash session as sections 2 and 3.

```bash
dfu -l
```

Confirm the DFU serial and internal flash again. Run the next command only for the intended board. Omit `:leave` so you can verify before rebooting.

```bash
(cd "$work" && sha256sum -c stm32-full.bin.sha256) &&
  test "$n" -gt 0 && test "$n" -le 262144 &&
  arm-none-eabi-objdump -h out/klipper.elf |
    awk '$2==".text" && $4=="08000000" && $5=="08000000" {ok=1}
         END {exit !ok}' &&
  dfu -s 0x08000000 -D "$bin"
```

### Read back the actual binary length

```bash
checkfile=$(mktemp -d "$work/check.XXXXXXXX")/readback.bin
dfu -s "0x08000000:$n" -U "$checkfile" &&
  sudo cmp "$bin" "$checkfile" && echo "FLASH VERIFICATION PASSED"
```

**Require the PASS message.** A completed upload alone does not prove equality. On failure, keep the board in DFU, preserve both files and investigate before resetting. See section 5.

### Return to normal USB operation

After a verified write or verified restore, release BOOT0 and tap STM32 RESET. Alternatively, shut down Linux cleanly and power-cycle the printer. Reconnect SSH if necessary. Allow USB to settle.

```bash
lsusb
ls -l /dev/serial/by-id/
sudo dmesg | grep -Ei 'stm32|ttyACM|df11|614e'
```

Expect `1d50:614e` and a path like `/dev/serial/by-id/usb-Klipper_stm32f401xc_<ID>-if00`. In `~/printer_data/config/MCU_ID.cfg`, set the [mcu] serial entry to the actual path. Leave the THR UART alone. After a host reboot, Klipper may already be running.

```bash
sudo systemctl restart klipper
sudo systemctl status klipper --no-pager
tail -F ~/printer_data/logs/klippy.log
```

Confirm fresh main MCU identification and initialization, no connection errors and Ready in Fluidd. Check stable cold temperatures before heating. Press Ctrl+C to exit the log viewer.

## 5. Restore a known-good backup

**Recovery only.** This overwrites all 256 KiB. Use a proven full dump from this same board and its original checksum. A dump taken after USB failed may contain the fault. Never use an unverified backup bundled with a generic image. Repeat sections 1 and 2 for a new session. Skip the regular firmware write.

Place the known-good pair in a separate directory as `stm32-full.bin` and `stm32-full.bin.sha256`. Enter its absolute directory below. Check that the checksum file names exactly that binary and verify the board identity and DFU listing again.

```bash
read -r -p "Known-good backup directory: " good
cd "${good:?Missing backup directory}"
dfu -l
stat -c '%s bytes' stm32-full.bin
sha256sum -c stm32-full.bin.sha256
```

Only after matching the board, 262144 bytes and a valid checksum, run this full restore.

```bash
test "$(stat -c %s stm32-full.bin)" = 262144 &&
  test "$(sha256sum stm32-full.bin)" = "$(cat stm32-full.bin.sha256)" &&
  dfu -s 0x08000000 -D stm32-full.bin
```

```bash
restored=$(mktemp -d "$work/restore.XXXXXXXX")/readback.bin
dfu -s 0x08000000:262144 -U "$restored" &&
  sudo cmp stm32-full.bin "$restored" && echo "RESTORE VERIFIED"
```

Only after RESTORE VERIFIED, follow the normal USB restart steps in section 4. The original firmware may require its original compatible host software.

### Troubleshooting

| Symptom | Next check |
|---|---|
| Absent from lsusb | Check power, internal USB and BOOT0 plus STM32 RESET. |
| 0483:df11 visible | DFU is active. Check serial and alt 0. |
| Stays in DFU after reset | Release BOOT0. Check boot selection and reset again. |
| No USB after writing | Recheck .text, offset, 8 MHz crystal and PA11/PA12. |
| Comparison fails | Stop. Check target, length, power and flash integrity. |
| USB works, Klipper fails | Check actual by-id path, MCU_ID.cfg and fresh logs. |
| MKS_THR timeout | Check ttyS0, 250000 baud and harness separately. |
| Read protection | Stop. Preserve contents. Do not unlock or erase. |

### Evidence and references

Confirmed in the reported session: hardware DFU, 256 KiB layout, direct-boot build, ELF address, 46272-byte readback and host reboot. Still unconfirmed: byte equality, normal USB return and successful MCU initialization. The full restore is a documented fallback, not a reported test.

- [Klipper installation](https://www.klipper3d.org/Installation.html)
- [Klipper bootloaders](https://www.klipper3d.org/Bootloaders.html)
- [dfu-util manual](https://dfu-util.sourceforge.net/dfu-util.1.html)
- [ST AN2606 system memory boot modes](https://www.st.com/resource/en/application_note/an2606-stm32-microcontroller-system-memory-boot-mode-stmicroelectronics.pdf)
