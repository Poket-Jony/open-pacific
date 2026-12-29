#!/system/bin/sh

MODDIR=${0%/*}
D=/data/user/0/com.oculus.os.trackingservice

mkdir -p "$D"

cp "$MODDIR/bin/libvirtualpose-v81.so" \
 "$D/libvirtualpose-v6.so"

chown 0:0 "$D/libvirtualpose-v6.so"
chmod 755 "$D/libvirtualpose-v6.so"
chcon u:object_r:system_file:s0 "$D/libvirtualpose-v6.so"

echo "32768 32768 32768 32768 0" > "$D/virtual_xbox_state"
echo "32768 32768 0 0" > "$D/virtual_xbox_position"

chown 1000:1000 "$D"/virtual_xbox_*
chmod 600 "$D"/virtual_xbox_*
chcon u:object_r:app_data_file:s0 "$D"/virtual_xbox_*
