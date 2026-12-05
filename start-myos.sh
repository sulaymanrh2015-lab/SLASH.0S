#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
pkill -9 -f com.termux.x11 2>/dev/null
rm -rf $TMPDIR/.X11-unix $TMPDIR/.X0-lock $TMPDIR/slash_user 2>/dev/null
export XDG_RUNTIME_DIR=${TMPDIR}
termux-x11 :0 >/dev/null 2>&1 &
sleep 3
am start --user 0 -n com.termux.x11/.MainActivity >/dev/null 2>&1
proot-distro login debian --shared-tmp -- bash -c "export DISPLAY=:0; python3 /usr/local/bin/myboot.py; python3 /usr/local/bin/slash_login.py"
CHOSEN=$(cat $TMPDIR/slash_user 2>/dev/null | tr -d '[:space:]')
[ -z "$CHOSEN" ] && CHOSEN="myos"
proot-distro login debian --user "$CHOSEN" --shared-tmp --bind /sdcard/Download:/home/"$CHOSEN"/Downloads -- bash -c "mkdir -p /tmp/rt-$CHOSEN && chmod 700 /tmp/rt-$CHOSEN; export DISPLAY=:0 XDG_RUNTIME_DIR=/tmp/rt-$CHOSEN; dbus-launch --exit-with-session startxfce4"
