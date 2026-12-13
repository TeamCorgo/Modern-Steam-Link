#!/bin/sh
#
# Run by the stock Steam Link firmware from the USB stick (mounted at /mnt/disk),
# very early in its boot (/etc/init.d/startup/S01config).
#
# Starts late-kexec.sh in the background and returns, so the stock boot carries
# on: Valve's software brings up HDMI and the Steam UI, then late-kexec.sh
# freezes it and kexecs into the Debian kernel on the stick, whose steamlink-drm
# driver keeps the display running. If anything fails, the stock firmware keeps
# running.

DISK=/mnt/disk
LOG=$DISK/var/log/steamlink-handover.log
[ -f "$LOG" ] && mv -f "$LOG" "$LOG.1"
exec >"$LOG" 2>&1
echo "run.sh: stock uptime $(cut -d' ' -f1 /proc/uptime)s"

echo "Resetting crashcounter"
fts-set steamlink.crashcounter 0

# S01config unmounts the stick once this script returns, so late-kexec.sh and
# slprobe run from /tmp and mount the stick again when they need it.
DEV=$(awk -v d="$DISK" '$2 == d { print $1 }' /proc/mounts)
echo "Late hand-over: kexec from the background once the Steam UI is up ($DEV)"
cp "$DISK/steamlink/factory_test/late-kexec.sh" "$DISK/boot/slprobe" /tmp/
sync
sh /tmp/late-kexec.sh "$DEV" </dev/null >/dev/null 2>&1 &
exit 0
