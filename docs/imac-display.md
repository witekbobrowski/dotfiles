# 5K iMac as a display

A late 2014 27" 5K iMac works as an external display for the MacBook Air (M2) over Thunderbolt, using [TargetBridge](https://github.com/swellweb/targetBridge). Apple's own Target Display Mode never supported the 5K iMacs.

## Everyday use

1. Connect the cable and open **TargetBridge Receiver** on the iMac.
2. On the MacBook Air, run:

```
$ imac-display
```

If it does not find the iMac, pass the address shown on the receiver's waiting screen: `imac-display <address>`.

The function lives in [`symlink/.zshrc`](../symlink/.zshrc). It turns off L4S if it is on, which asks for your password about once per restart. Then it quits TargetBridge if it is running and opens it like this:

```
open --env RAW=1 --env MPVP=2 -a TargetBridge --args \
    --connect --receiver auto --mode extended --preset 5k60 --path thunderbolt
```

## Setup

- **Cable:** Thunderbolt 2 cable with Apple's Thunderbolt 3 (USB-C) to Thunderbolt 2 adapter. Both Macs then show a Thunderbolt Bridge in Network settings. "Self-assigned IP" there is normal.
- **iMac:** macOS 15 through OpenCore Legacy Patcher, and the TargetBridge receiver app. Do not install macOS updates without checking OpenCore Legacy Patcher first, and keep automatic updates off.
- **MacBook Air:** the TargetBridge sender app, with Screen Recording allowed in Privacy & Security.
- **Both Macs:** MTU 9000 on the Thunderbolt Bridge, set with `sudo networksetup -setMTU bridge0 9000`. It survives restarts. The numbers for L4S below were measured with it, but on its own it was no faster than the default. Undo with `1500`.

Tested with TargetBridge 3.6.2 on both sides.

## Why these options

| Option | Reason |
| --- | --- |
| `RAW=1` | Sends uncompressed frames. This iMac cannot decode HEVC in hardware, so compressed 5K lagged, and 4K made text blurry. |
| `MPVP=2` | Allows 2 frames in flight instead of 3, to keep latency down. |
| `--preset 5k60` | Native resolution, so text stays sharp. |
| L4S off | With `net.inet.tcp.l4s` on, constant motion dropped to about 20 fps for 11–37 seconds at a time. Turning it off raised the five-minute average from 34 to 45 fps. It applies to every connection on the MacBook Air. Undo with `sudo sysctl net.inet.tcp.l4s=1`. |

`RAW` and `MPVP` are undocumented and read only at launch. If a TargetBridge update brings the lag back, check that they still exist.

## What to expect

Measured on 30 December 2026:

- **Frame rate:** about 47–52 fps in constant motion, using up to 9.2 Gb/s. It dropped to about 30 fps when the MacBook Air was busy. A full 60 fps would need 10.6 Gb/s.
- **iMac power:** 166 W on average (155–174 W) in constant motion at about 20% brightness. This comes from the iMac's internal sensor, so the draw at the wall should be somewhat higher.

## Troubleshooting

- **Sound moves to the iMac:** turn off audio streaming in TargetBridge on the MacBook Air.
- **Laggy again:** TargetBridge was probably opened from the Dock, without `RAW`. Run `imac-display`.
- **Long slow spells:** `sysctl net.inet.tcp.l4s` should print 0. Run `imac-display` again if it prints 1.
- **Slower than usual:** close heavy apps on the MacBook Air and turn off verbose logging in TargetBridge.
