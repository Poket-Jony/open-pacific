#!/system/bin/sh

MOD=/data/adb/modules/openpacific-xbox
PATCH="$MOD/bin/mempatch"
LOG=/data/local/tmp/oculus-position-patch.log

exec >> "$LOG" 2>&1

echo "=== Oculus Position Patch V2 ==="

PATCHED=""

while true; do
    [ -d "$MOD" ] || exit 0
    [ -f "$MOD/disable" ] && exit 0
    [ -f "$MOD/remove" ] && exit 0

    PID=""

    for P in /proc/[0-9]*; do
        CMD=$(cat "$P/cmdline" 2>/dev/null | tr '\000' '\n')

        if [ "$CMD" = "com.oculus.vrshell" ]; then
            PID=${P##*/}
            break
        fi
    done

    if [ -n "$PID" ] && [ "$PID" != "$PATCHED" ]; then
        BASE=""

        while read -r RANGE PERM OFFSET DEV INODE LIB; do
            case "$LIB" in
                */VrDriver.apk)
                    if [ "$PERM" = "r-xp" ] && [ "$OFFSET" = "00e03000" ]; then
                        BASE=${RANGE%-*}
                        break
                    fi
                    ;;
            esac
        done < "/proc/$PID/maps"

        if [ -n "$BASE" ]; then
            HEX=$(printf '%08x' $((0x$BASE + 0x7522a)))
            HEX=${HEX#${HEX%????????}}
            ADDR=0x$HEX

            echo "PID=$PID BASE=$BASE ADDR=$ADDR"

            (
                kill -STOP "$PID" || exit 1
                trap 'kill -CONT "$PID"' EXIT

                "$PATCH" "$PID" "$ADDR" \
                    00f11381 13e100bf ||
                "$PATCH" "$PID" "$ADDR" \
                    13e100bf 13e100bf
            ) && PATCHED=$PID
        fi
    fi

    sleep 5
done
