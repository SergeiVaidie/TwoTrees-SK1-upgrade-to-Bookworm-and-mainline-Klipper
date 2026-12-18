#!/bin/sh
# Read-only checks for the Linux host. No IPs, SSIDs or board serials printed.
set -eu
for unit in klipper moonraker makerbase-client systemd-networkd systemd-resolved wpa_supplicant@wlan0 NetworkManager; do
    state=$(systemctl is-active "$unit.service" 2>/dev/null || true)
    printf '%-26s %s\n' "$unit" "${state:-unknown}"
done
for name in eth0 wlan0; do
    if [ ! -d "/sys/class/net/$name" ]; then
        printf '%s missing\n' "$name"
    elif ip -4 -o addr show dev "$name" scope global | grep -q 'inet '; then
        printf '%s has an IPv4 address\n' "$name"
    else
        printf '%s has no global IPv4 address\n' "$name"
    fi
done
set -- /dev/serial/by-id/usb-Klipper_stm32f401xc_*-if00
if [ -c "$1" ]; then
    printf 'Matching mainboard USB devices: %s\n' "$#"
else
    echo 'No matching Klipper STM32F401 device'
fi
if [ -c /dev/ttyS0 ]; then echo 'Toolhead UART device present'; else echo 'Toolhead UART device missing'; fi
