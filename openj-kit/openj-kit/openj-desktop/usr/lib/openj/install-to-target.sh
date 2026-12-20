#!/usr/bin/env bash
# Chamado pelo instalador (Calamares) na sessão live: instala o OpenJ no sistema novo.
ROOT="${1:-}"
case "$ROOT" in
    ""|*"@@"*|*'${'*) ROOT="$(ls -d /tmp/calamares-root-* 2>/dev/null | head -1)" ;;
esac
if [ -z "$ROOT" ] || [ ! -d "$ROOT" ]; then
    echo "OpenJ: não achei o sistema de destino."
    exit 0
fi
SRC=""
for d in /cdrom /run/live/medium /media/cdrom0; do
    if [ -f "$d/openj/openj-desktop.deb" ]; then SRC="$d/openj"; break; fi
done
if [ -z "$SRC" ]; then
    echo "OpenJ: pacote não encontrado na mídia."
    exit 0
fi
mkdir -p "$ROOT/tmp/openj"
cp "$SRC/openj-desktop.deb" "$ROOT/tmp/openj/"
chroot "$ROOT" dpkg -i /tmp/openj/openj-desktop.deb || chroot "$ROOT" apt-get -f install -y || true
rm -rf "$ROOT/tmp/openj"
exit 0
