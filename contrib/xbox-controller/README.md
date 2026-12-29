# Xbox Wireless Controller as an Oculus Go remote (experimental v8.4)

An opt-in accessibility/maintenance contribution by Serge. Developed and
tested on his unlocked Oculus Go (pacific) running OpenPacific with Magisk.
The goal is to use a conventional Xbox Bluetooth gamepad in the VR shell
and apps when the original 3DoF remote is unavailable, rather than relying
on launcher-specific Android key mappings.

## Controls

| Xbox control | Virtual remote action |
| --- | --- |
| A / B | Select / Back |
| Left stick | Aim the VR pointer (yaw and pitch) |
| Right stick | Translate virtual controller horizontally / in depth |
| RB / RT | Raise / lower the virtual controller |
| D-pad | Touchpad/scroll emulation (vertical direction corrected) |
| R3 | Recenter aim and controller placement |
| Start | Oculus Home button, including long press |
| Select | Android wake key |
| LB / LT | Volume up / down |

The gamepad is exclusively grabbed while the module is active to prevent
duplicate Android input. Pair it normally in Bluetooth settings before
enabling the module. The exact controller name and axis ranges used on the
test device were Xbox Wireless Controller, 0..65535 for the sticks, and
0..1023 for the triggers. Other revisions are not verified.

## Scope and limitations

- Developed against OpenPacific base commit
  `4b17b8b37f46fc2131954531e03b5b69a1682872`.
- Android 7.1/API 25, ARM64 TrackingService and ARM32 VR shell.
- Requires a working stock-derived system, root-capable adbd, Magisk and
  an existing Oculus remote identity in the tracking service. First-time
  setup without a previously saved remote identity is not verified.
- Native pose layouts and instruction offsets are specific to the tested
  firmware. The runtime patch tool verifies old bytes before writing.
  The smali patcher rejects unrecognized stock disassemblies. Do not
  disable these checks or assume compatibility with another firmware.
- The original remote connection path is replaced while this module is
  active. Disable the module to use the original path again.
- Wake from prolonged standby: Select and volume controls were added as
  a practical workaround. Long Home at the pre-desktop wake screen
  was not reliably validated; Home works once the shell is running.
- The author's installed v8.4 module was functional. The standalone
  packaging/build workflow below was reconstructed from the working
  backup and is not yet independently tested end-to-end on hardware.
- Source-only: no firmware, vendor APK/ODEX, or compiled libraries
  are included. Users compile against their own unlocked firmware.

## Build locally

From the repository root, prepare the normal OpenPacific firmware inputs
and boot classpath (`work/firmware/system.img`,
`work/fw/boot/arm64/boot.art` and `boot.oat`, including the companion
boot classpath files). Use the repository's smali/baksmali 3.0.9 tools.
Connect a booted headset for dex2oat. Build with the Android NDK toolchain
on PATH, or use Termux clang on an ARM64 phone.

```sh
adb root
adb wait-for-device
adb shell id
bash contrib/xbox-controller/build.sh
# On Termux with a working adb shim and clang:
# CC=clang bash contrib/xbox-controller/build.sh
```

If the deodexed file differs from the tested original, the build stops.
Do not force a patch onto an unknown version. The build outputs a module
directory and two independent Magisk late-start scripts, not a flashable
system image or a Magisk Manager installation zip.

## Install on your own unlocked device

Keep the original bootable slot and a backup of any existing
`openpacific-xbox` module and related service scripts. The following
commands assume a fresh installation (if updating an existing module,
back it up and remove old copies first). Do not run these commands while
a different VR controller modification is installed.

```sh
adb root
adb wait-for-device
adb shell id
adb shell 'test "$(id -u)" = 0 && test -d /data/adb/modules'
adb shell 'test ! -e /data/adb/modules/openpacific-xbox && test ! -e /data/adb/service.d/oculus-home-patch.sh && test ! -e /data/adb/service.d/95-vr-position.sh'
# Continue only if both checks returned success.
adb shell 'mkdir -p /data/adb/modules/openpacific-xbox /data/adb/service.d'
adb push work/xbox-controller/module/. /data/adb/modules/openpacific-xbox/
adb push work/xbox-controller/service.d/oculus-home-patch.sh /data/adb/service.d/
adb push work/xbox-controller/service.d/95-vr-position.sh /data/adb/service.d/
adb shell 'chmod 755 /data/adb/modules/openpacific-xbox/*.sh /data/adb/modules/openpacific-xbox/bin/* /data/adb/service.d/oculus-home-patch.sh /data/adb/service.d/95-vr-position.sh'
adb reboot
```

On Termux use the appropriate `termux-adb` shim instead of `adb`.
No additional su grant is needed for the installation commands when
adbd already runs as root. The persistent module itself relies on Magisk.

After waking and entering the VR desktop, check the following:

```sh
adb root
adb wait-for-device
adb shell dumpsys TrackingService
adb shell cat /data/local/tmp/openpacific-xbox.log
adb shell cat /data/local/tmp/oculus-home-patch.log
adb shell cat /data/local/tmp/oculus-position-patch.log
```

Expected while active: remote Connected: yes, valid orientation, and
position values changing with the right stick/RB/RT. Test VR pointer,
select/back, scroll, Home, wake, sleep and reconnection.

## Rollback

```sh
adb root
adb wait-for-device
adb shell 'touch /data/adb/modules/openpacific-xbox/disable'
adb reboot
```

Both external scripts check the disable/remove markers, and all runtime
instruction changes disappear on reboot. No persistent OEM partition
changes are performed by this module. If the device cannot boot, use
the existing OpenPacific stock-slot recovery instructions.

## Implementation

- `patch_tracking.py` applies the original helper additions and remote
  lifecycle changes to locally deodexed TrackingService.
- `native/xbox-grab-v84.c` reads Linux input and publishes the controller
  state, handling reconnects through the module watchdog.
- `native/virtualpose-v81.c` implements synthetic pose and translation.
- `service.d/` re-applies checked Home and VR shell position fixes
  after process restarts. These are kept separate to reproduce the
  author's persistent configuration without relying on Android's absent
  awk tool.
