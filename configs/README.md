# Reference snippets

Inspect your existing files first. These are examples for an SK1 with the matching hardware. They are incomplete by design. Edit the existing sections once. Duplicate Klipper sections or a mismatched pin assignment can cause startup errors or unsafe behaviour.

- [Controller paths](controllers.cfg.example) shows the distinction between the main USB board and UART toolhead. Use your actual USB path from `ls -l /dev/serial/by-id/`.
- [Ethernet](10-sk1-eth0.network.example) and [Wi-Fi](10-sk1-wlan0.network.example) show the reference DHCP metrics for systemd-networkd. See [networking](../docs/Networking.md) before adapting them.

The reference bed heater output is PB10. The factory sensor input is PA0. The PA1 repair is specific to a rewired printer. Check the wiring before choosing a sensor input. Never reuse another machine’s probe offset or calibration.
