# Validation log and acceptance checklist

| Evidence | Result |
|---|---|
| Reference printer | Boot, screen, Wi-Fi setup without Ethernet, automatic reconnect, password change and second network reported working |
| Wired networking | eth0 and wlan0 received addresses together. Ethernet was reported working |
| Second eMMC with reference software | Full write readback matched the image. Printer operation confirmed |
| Public release candidate | Filesystem and archive integrity verified. First boot and physical acceptance pending. |
| STM32 DFU report | Direct-boot build, ROM detection, 256 KiB geometry and binary-length readback observed. Final comparison and complete reinitialization pending |
| Restore procedure | Command flow tested against simulated files. No hardware restore result recorded |

## Record per printer

- [ ] Confirm the board revision, display version, bootloader layout and wiring.
- [ ] Verify the disk image, spare eMMC and recovery copy. Retain your own calibration.
- [ ] Check first-boot identity, replace passwords and review LAN trust and remote access.
- [ ] Check touchscreen, Fluidd and the [network relocation sequence](Networking.md).
- [ ] Verify both controllers identify themselves in the current Klipper log.
- [ ] Verify cold temperatures, emergency stop and the remaining [Klipper configuration checks](https://www.klipper3d.org/Config_checks.html).
- [ ] Calibrate the probe, Z offset, bed mesh, PID and input shaper. Supervise the first print.
- [ ] Record image version and results without credentials, serial numbers or customer data.
