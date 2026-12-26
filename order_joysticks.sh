#!/usr/bin/env bash
set -euo pipefail

DRIVER="/sys/bus/hid/drivers/hid-generic"

# Change order for your sticks.
# Thrustmaster	044F
# Logitech	046D
# Saitek	06A3
# Saitek/Mad Catz devices (some models)	0738
# VKB	231D	Sticks, throttles, pedals
# WINWING	4098	Orion and other flight controls
# VIRPIL Controls	3344	Many current VPC devices; some device listings also show 03EB
# CH Products	068E	Fighterstick, Pro Throttle, pedals
# Turtle Beach / VelocityOne	10F5	Turtle Beach USB vendor ID
# HORI	0F0D	Some HOTAS devices
FLIGHTSTICK="0003:044F:B10A.0046"
THROTTLE="0003:044F:B687.0044"

if [[ $EUID -ne 0 ]]; then
    exec sudo "$0" "$@"
fi

if [[ ! -d "$DRIVER" ]]; then
    echo "ERROR: hid-generic driver not found"
    exit 1
fi

echo "Unbinding Thrustmaster devices..."

echo -n "$THROTTLE" > "$DRIVER/unbind"
echo -n "$FLIGHTSTICK" > "$DRIVER/unbind"

sleep 1

echo "Binding flight stick first..."
echo -n "$FLIGHTSTICK" > "$DRIVER/bind"

sleep 1

echo "Binding throttle second..."
echo -n "$THROTTLE" > "$DRIVER/bind"

sleep 1

echo
echo "Joystick assignments:"

for j in /dev/input/js*; do
    [[ -e "$j" ]] || continue
    printf "%-20s %s\n" "$j" \
        "$(cat "/sys/class/input/${j##*/}/device/name")"
done
