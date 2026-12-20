#!/usr/bin/env bash
# Monta o pacote openj-desktop_1.0.0_all.deb (na raiz do kit).
set -euo pipefail
cd "$(dirname "$0")/.."
SRC=openj-desktop

# sua tela azul (se você colocou branding/bluescreen.png)
if [ -f branding/bluescreen.png ]; then
    install -D -m 644 branding/bluescreen.png "$SRC/usr/share/openj/bluescreen.png"
fi

# links e pastas que o GitHub/zip não guardam direito
mkdir -p "$SRC/OpenJ/Windows/System32" "$SRC/OpenJ/Programas" "$SRC/etc/systemd/system/multi-user.target.wants"
ln -sfn /home "$SRC/OpenJ/Usuários"
ln -sfn /usr/lib/systemd/system/openj-firstboot.service \
    "$SRC/etc/systemd/system/multi-user.target.wants/openj-firstboot.service"

# nada de cache do Python dentro do pacote
find "$SRC" -name __pycache__ -prune -exec rm -rf {} +

# permissões
chmod 755 "$SRC"/DEBIAN/postinst "$SRC"/usr/bin/openj-* "$SRC"/usr/lib/openj/*.sh
find "$SRC" -type d -exec chmod 755 {} +

dpkg-deb --root-owner-group --build "$SRC" openj-desktop_1.0.0_all.deb
echo "Pacote criado: $(pwd)/openj-desktop_1.0.0_all.deb"
