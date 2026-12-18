# Hardware and access precautions

This is an independent community project. TwoTrees and Makerbase have not endorsed this guide. Hardware and display revisions can differ even when printers share a model name.

- Save the original eMMC, configuration and board-specific firmware separately. Reinstalling an eMMC cannot undo a controller flash.
- Disconnect mains power before changing cabling or removing boards. Do not probe live mains circuitry. Seek qualified help if the controls or connector polarity are uncertain.
- Confirm the bed thermistor input with power disconnected. Check stable room-temperature readings with heaters off, then verify emergency stop, heaters, endstops, motion and probe operation using [Klipper’s checks](https://www.klipper3d.org/Config_checks.html). Disconnect power if temperatures rise unexpectedly.
- Run on an isolated network at first boot. Replace shared credentials immediately. Review Moonraker trusted clients, SSH, remote access and camera settings before joining a shared LAN. Do not forward printer ports to the internet.
- Verify the correct firmware target and bootloader layout. An offset of zero can overwrite a secondary loader. Stop on failed verification or an uncertain board match.
