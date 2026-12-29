#!/system/bin/sh

MODDIR=${0%/*}
LOG=/data/local/tmp/openpacific-xbox.log

exec >> "$LOG" 2>&1

echo "=== OpenPacific V8.4 ==="
date

GRAB=0

while true; do

    if [ -f "$MODDIR/disable" ] || [ -f "$MODDIR/remove" ]; then
        [ "$GRAB" != 0 ] && kill -TERM "$GRAB"
        exit 0
    fi

    if [ "$GRAB" = 0 ] || ! kill -0 "$GRAB" 2>/dev/null; then
        GRAB=0

        for F in /sys/class/input/event*/device/name; do
            case "$(cat "$F" 2>/dev/null)" in
                *Xbox*Wireless*Controller*)
                    DEV=${F%/device/name}
                    DEV=/dev/input/${DEV##*/}

                    "$MODDIR/bin/xbox-grab-v84" "$DEV" &
                    GRAB=$!
                    echo "Xbox Grab PID=$GRAB DEV=$DEV"
                    break
                    ;;
            esac
        done
    fi

    sleep 2
done
