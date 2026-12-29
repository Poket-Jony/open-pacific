#!/system/bin/sh

MOD=/data/adb/modules/openpacific-xbox
PATCH="$MOD/bin/mempatch"
LOG=/data/local/tmp/oculus-home-patch.log

exec >> "$LOG" 2>&1

echo "=== Oculus Home Patch V2 ==="
PATCHED=""

while true; do
    [ -d "$MOD" ] || exit 0
    [ -f "$MOD/disable" ] && exit 0
    [ -f "$MOD/remove" ] && exit 0

    PID=""

    for P in /proc/[0-9]*; do
        CMD=$(cat "$P/cmdline" 2>/dev/null | tr '\000' '\n')

        if [ "$CMD" = "com.oculus.os.trackingservice" ]; then
            PID=${P##*/}
            break
        fi
    done

    if [ -n "$PID" ] && [ "$PID" != "$PATCHED" ]; then
        BASE=""

        while read -r RANGE PERM OFFSET DEV INODE LIB; do
            case "$LIB" in
                */libbleremote.so)
                    if [ "$PERM" = "r-xp" ] && [ "$OFFSET" = "00000000" ]; then
                        BASE=${RANGE%-*}
                        break
                    fi
                    ;;
            esac
        done < "/proc/$PID/maps"

        if [ -n "$BASE" ]; then
            ADDR=$((0x$BASE+0x280ac))

            echo "PID=$PID BASE=$BASE ADDR=$ADDR"

            (
                kill -STOP "$PID" || exit 1
                trap 'kill -CONT "$PID"' EXIT

                "$PATCH" "$PID" "$ADDR" \
                    8e4e4039cf011d12 \
                    8f0c03538e000f2a
            ) && PATCHED=$PID
        fi
    fi

    sleep 5
done
