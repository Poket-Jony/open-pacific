#!/usr/bin/env bash
# Build locally from the owner's unlocked firmware; no OEM files are shipped.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
# shellcheck source=../../scripts/lib.sh
source "$ROOT/scripts/lib.sh"
need adb java python3 zip debugfs
ensure_smali_tools
require_device
if [ "$(adb shell getprop ro.product.device | tr -d '\r')" != pacific ]; then
    echo "Expected an Oculus Go (pacific)" >&2; exit 1
fi
SRC="${SRC:-$ROOT/work/firmware/system.img}"
BOOT="${BOOT_ART:-$ROOT/work/fw/boot/arm64/boot.art}"
CC="${CC:-aarch64-linux-android24-clang}"
W="$ROOT/work/xbox-controller"
test -s "$SRC"
test -s "$BOOT"
test -s "${BOOT%.art}.oat"
command -v "$CC" >/dev/null
mkdir -p "$W"
mkdir -p "$W/module/bin" "$W/module/system/priv-app/TrackingService/oat/arm64" "$W/service.d"
rm -rf "$W/smali"
rm -f "$W/stock.odex" "$W/classes.dex" "$W/compile.jar"
debugfs -R "dump /system/priv-app/TrackingService/oat/arm64/TrackingService.odex $W/stock.odex" "$SRC"
test -s "$W/stock.odex"
java -jar "$BAKSMALI" deodex -a 25 -b "${BOOT%.art}.oat" "$W/stock.odex" -o "$W/smali"
python3 "$HERE/patch_tracking.py" "$W/smali"
java -jar "$SMALI" assemble -a 25 "$W/smali" -o "$W/classes.dex"
(cd "$W" && zip -q compile.jar classes.dex)
device_dex2oat "$W/compile.jar" /system/priv-app/TrackingService/TrackingService.apk \
    "$W/module/system/priv-app/TrackingService/oat/arm64/TrackingService.odex" "$BOOT"
"$CC" --target=aarch64-linux-android24 -O2 "$HERE/native/xbox-grab-v84.c" -o "$W/module/bin/xbox-grab-v84"
"$CC" --target=aarch64-linux-android24 -O2 "$HERE/native/mempatch.c" -o "$W/module/bin/mempatch"
"$CC" --target=aarch64-linux-android24 -D_GNU_SOURCE -std=gnu11 -shared -fPIC -O2 \
    "$HERE/native/virtualpose-v81.c" -o "$W/module/bin/libvirtualpose-v81.so" -lm -ldl -llog
cp "$HERE/module/"* "$W/module/"
cp "$HERE/service.d/"*.sh "$W/service.d/"
chmod 755 "$W/module/"*.sh "$W/module/bin/"* "$W/service.d/"*.sh
echo "Build complete: $W/module and $W/service.d"
echo "Read $HERE/README.md before installing."
