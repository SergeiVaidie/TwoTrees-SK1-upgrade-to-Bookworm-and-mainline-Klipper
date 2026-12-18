# Fix “Timer too close” during touchscreen calibration

If your SK1 shows `MKS_THR: Timer too close` during input shaper calibration on rc2, you can fix it in Fluidd without reflashing. **Skip this if you installed rc2.1.**

1. With the printer idle, open **Fluidd → Configuration → fluidd_macros.cfg**. Save a backup.
2. If you already have a `[gcode_macro SHAPER_CALIBRATE]` section, don’t add a second one. Otherwise paste this at the end of the file.

```ini
[gcode_macro SHAPER_CALIBRATE]
rename_existing: SHAPER_CALIBRATE_BASE
gcode:
    M104 S0
    SHAPER_CALIBRATE_BASE {rawparams}
```

3. Click **Save & Restart**. Once Klipper is ready, run input shaper calibration from the touchscreen.

The nozzle may heat to 140 °C during homing. Its target should drop to 0 °C when calibration starts. The macro also turns off nozzle heating when you run `SHAPER_CALIBRATE` from the console.

After both axes finish, the touchscreen saves the results. Klipper restarts automatically. This is normal.
