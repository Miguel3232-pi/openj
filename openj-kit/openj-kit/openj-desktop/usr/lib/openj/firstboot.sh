#!/usr/bin/env bash
# Roda uma vez, como root, quando houver internet: instala Chrome e Wine.
set -u
ESTADO=/var/lib/openj
mkdir -p "$ESTADO"
exec >>/var/log/openj-firstboot.log 2>&1
echo "== $(date) =="
[ -f "$ESTADO/firstboot-done" ] && exit 0

if ! curl -fsI --max-time 15 https://dl.google.com >/dev/null; then
    echo "Sem internet agora; tento de novo no próximo boot."
    exit 0
fi

export DEBIAN_FRONTEND=noninteractive
dpkg --add-architecture i386
apt-get update

if curl -fsSL -o /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb; then
    apt-get install -y /tmp/chrome.deb
    rm -f /tmp/chrome.deb
fi
apt-get install -y python3-pyqt6
apt-get install -y wine winetricks

for d in /run/user/*; do
    uid="${d##*/}"
    usuario="$(id -nu "$uid" 2>/dev/null)" || continue
    runuser -u "$usuario" -- env DBUS_SESSION_BUS_ADDRESS="unix:path=$d/bus" \
        notify-send "OpenJ" "Chrome e suporte a programas .exe (Wine) instalados." 2>/dev/null || true
done

touch "$ESTADO/firstboot-done"
