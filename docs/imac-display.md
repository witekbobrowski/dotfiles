# 5K iMac as a display

A late 2014 27" 5K iMac works as an external display for the MacBook Air (M2) over Thunderbolt, using a modified build of [TargetBridge](https://github.com/swellweb/targetBridge) called **TargetBridge Next**. Apple's own Target Display Mode never supported the 5K iMacs.

## Everyday use

1. Connect the cable and log in on the iMac. **TargetBridge Receiver Next** opens by itself as a login item and shows a waiting screen.
2. On the MacBook Air, run:

```
$ imac-display
```

If it does not find the iMac, pass the address shown on the receiver's waiting screen: `imac-display <address>`.

The function lives in [`symlink/.zshrc`](../symlink/.zshrc). It turns off L4S if it is on, which asks for your password about once per restart. Then it quits TargetBridge Next and the regular TargetBridge if they are running, because only one of them may run, and opens the new one like this:

```
open "$HOME/Applications/TargetBridge Next.app" --args \
    --connect --receiver auto --mode extended --preset 5k60bc7 --path thunderbolt
```

## Setup

- **Cable:** Thunderbolt 2 cable with Apple's Thunderbolt 3 (USB-C) to Thunderbolt 2 adapter. Both Macs then show a Thunderbolt Bridge in Network settings. "Self-assigned IP" there is normal.
- **iMac:** macOS 15 through OpenCore Legacy Patcher, and TargetBridge Receiver Next (build 6 or later) as a login item. The regular receiver can stay installed, but must not open at login too: both use the same port. Do not install macOS updates without checking OpenCore Legacy Patcher first, and keep automatic updates off.
- **MacBook Air:** TargetBridge Next in `~/Applications`, with Screen Recording allowed in Privacy & Security. Builds signed with the same certificate keep that permission.
- **Both Macs:** MTU 9000 on the Thunderbolt Bridge, set with `sudo networksetup -setMTU bridge0 9000`. It survives restarts. On its own it was no faster than the default, but everything here was measured with it. Undo with `1500`.

TargetBridge Next is based on the unreleased TargetBridge 4.0 branch ([#234](https://github.com/swellweb/targetBridge/pull/234)). The changes are in a local branch, `feat/bc7-low-latency`, and are not published. The regular TargetBridge 3.6.2 does not know the `5k60bc7` preset.

## Why these options

| Option | Reason |
| --- | --- |
| `--preset 5k60bc7` | Native resolution, compressed on the GPU as BC7, which the iMac's graphics card shows directly. This iMac cannot decode HEVC in hardware, and uncompressed frames need more bandwidth. |
| `--path thunderbolt` | Never falls back to Wi-Fi, which is far too slow. |
| Wait for display refresh (on the iMac) | One frame per screen refresh, so moving pictures do not wobble. It adds about one refresh (17 ms) of delay. |
| L4S off | With `net.inet.tcp.l4s` on, constant motion with uncompressed frames dropped to about 20 fps for 11–37 seconds at a time. Turning it off raised the five-minute average from 34 to 45 fps. Not measured again with BC7, so it stays off. It applies to every connection on the MacBook Air. Undo with `sudo sysctl net.inet.tcp.l4s=1`. |

No environment variables are needed. `RAW` and `MPVP` were for the regular TargetBridge.

## What to expect

Measured on 31 December 2026 in constant motion:

- **Frame rate:** about 53–55 fps. Some frames are lost in screen capture on the MacBook Air. A still screen sends almost nothing, and the pointer is sent separately, so it stays smooth.
- **Delay:** typically 25–33 ms from capture to the iMac's screen. About 4% of the frames appear one refresh late.
- **Bandwidth:** 1–2 Gb/s. A full 60 fps where everything changes needs about 7 Gb/s.
- **iMac:** the graphics chip stays around 80 °C and the fan near its minimum, on the waiting screen too.

## Troubleshooting

- **Sound on the iMac:** pick the TargetBridge output in the sound menu. It is only there while connected and needs the audio driver, installed from Settings > Audio in TargetBridge Next. If sound moves to the iMac by itself, turn off "Select audio output automatically" in the session.
- **iMac's microphone:** pick the TargetBridge input in the sound menu. It needs "Offer the receiver's microphone" in the session settings, receiver build 7 or later, and microphone access for the receiver on the iMac. The iMac records only while an app uses it, and only over the Thunderbolt cable.
- **Laggy again:** the regular TargetBridge was probably opened instead. Run `imac-display`.
- **Long slow spells:** `sysctl net.inet.tcp.l4s` should print 0. Run `imac-display` again if it prints 1.
- **Slower than usual:** close heavy apps on the MacBook Air and turn off verbose logging in TargetBridge.
