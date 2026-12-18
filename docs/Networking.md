# Touchscreen Wi-Fi and Ethernet

## Why changing networks failed

The upgraded printer joined the workshop Wi-Fi, but moving to a different network could leave the stock display unable to configure a replacement. Removing the old NetworkManager profile restored setup. The factory image used a dedicated wpa_supplicant instance, while the upgraded system initially used NetworkManager. The display client expects wlan0 and eth0 and sends commands addressing Wi-Fi network ID 0.

The reference build restores the dedicated Wi-Fi control path. It uses systemd-networkd for DHCP instead of the factory dhcpcd service. The tests below support this combination. They do not establish a single cause for every connection failure.

## Reference settings

| Function | Setting |
|---|---|
| Interface naming | Kernel argument `net.ifnames=0` in the boot environment |
| Wi-Fi | `wpa_supplicant@wlan0.service` with `/etc/wpa_supplicant/wpa_supplicant-wlan0.conf` |
| Touchscreen | `makerbase-client.service` uses the wpa_supplicant control socket |
| Addressing | [eth0 metric 100](../configs/10-sk1-eth0.network.example) and [wlan0 metric 600](../configs/10-sk1-wlan0.network.example) |
| DNS | systemd-resolved |
| NetworkManager | Masked on the reference build |

The Wi-Fi file is root-only, permits saving through `update_config=1` and starts with one disabled placeholder entry. Do not share it after entering a password. Set the correct two-letter country before enabling Wi-Fi. Use the touchscreen for network selection. Avoid configuring two managers on the same interface.

**Do not change network managers over your only SSH connection.** Test on a spare module with local recovery access. A stock SK1 may use different service names.

## Test a move between networks

1. Disconnect Ethernet and join a test access point using the display. Check Fluidd and reboot.
2. Turn off the printer, make that access point unavailable and start a second one with a different name and password.
3. Start the printer. Select the second network on the display. Verify access and repeat after reboot.
4. With Wi-Fi unavailable, connect Ethernet to a DHCP router. Confirm Fluidd opens at its wired address. Re-enable Wi-Fi and check both interfaces.
5. Remove test credentials before handing a printer to someone else.

## Diagnose locally

Run `sh scripts/check-sk1.sh` from the repository. For more detail, use `ip -br address`, `ip route`, `networkctl` and `sudo wpa_cli -i wlan0 status` locally. Redact private data before sharing any output. If an address exists but Fluidd fails, check the web server and Moonraker before changing the Wi-Fi profile.
