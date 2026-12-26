# Thrustmaster Joystick Reordering

A small Linux utility to prioritize the Thrustmaster T.16000M flight stick over the TWCS throttle when assigning legacy joystick devices (`/dev/input/js*`).

## Problem

Linux assigns joystick device numbers dynamically as input devices register.

With the current USB configuration, the TWCS throttle is registered before the T.16000M:

| Device | USB Vendor:Product | Current device |
|---|---|---|
| Thrustmaster TWCS Throttle | `044f:b687` | `/dev/input/js0` |
| Thrustmaster T.16000M | `044f:b10a` | `/dev/input/js1` |
| Wacom Intuos3 | — | `/dev/input/js2` |

Some applications expect the primary flight stick to be `/dev/input/js0`.

## Solution

The script temporarily unbinds both Thrustmaster HID devices from the Linux `hid-generic` driver and rebinds them in the desired order:

1. T.16000M flight stick
2. TWCS throttle

The Wacom tablet and other USB devices are left untouched.

## Requirements

- Linux with the `hid-generic` driver.
- The `joydev` kernel module.
- Bash.
- Root privileges (the script invokes `sudo` automatically).
- Both Thrustmaster devices connected.

## Installation

Create the script:

```bash
mkdir -p ~/bin
nano ~/bin/order_joysticks.sh
```

Make it executable:

```bash
chmod +x ~/bin/order_joysticks.sh
```

## Usage

Run:

```bash
~/bin/reorder-joysticks.sh
```

The script will:

1. Unbind both Thrustmaster devices.
2. Bind the T.16000M.
3. Bind the TWCS throttle.
4. Display the resulting joystick assignments.

## Expected Result

```text
/dev/input/js0       Thrustmaster T.16000M
/dev/input/js1       Thrustmaster TWCS Throttle
/dev/input/js2       Wacom Intuos3 6x11 Pad
```

## Important Notes

### Device identifiers

The current script uses HID device instance identifiers:

- `0003:044F:B10A.0046` — T.16000M
- `0003:044F:B687.0044` — TWCS

The numeric suffixes (`.0046` and `.0044`) are dynamically assigned by the kernel. They may change after reboot or USB reconnection.

A future improvement should discover these identifiers dynamically using their USB vendor and product IDs.

### Device interruption

Unbinding a HID device temporarily disconnects its associated input interfaces.

Do not run the script while using either controller in a game or other application.

### Persistence

The script must currently be executed manually after the devices are initialized.

It has not yet been configured as a systemd service.

### Kernel behavior

Joystick numbering is controlled by the Linux `joydev` subsystem. Rebinding HID devices is an attempt to influence registration order, not a guaranteed mechanism for assigning specific joystick numbers.

Verify the resulting assignments before relying on them.

## Troubleshooting

Inspect joystick assignments:

```bash
for j in /dev/input/js*; do
    echo "$j: $(cat /sys/class/input/${j##*/}/device/name)"
done
```

Inspect HID devices:

```bash
ls /sys/bus/hid/devices/0003:044F:*
```

Inspect the HID driver:

```bash
ls -l /sys/bus/hid/drivers/hid-generic/
```

If the expected ordering is not achieved, do not repeatedly unbind devices while applications are using them.
