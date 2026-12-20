#!/usr/bin/env bash
# Gera a ISO do OpenJ a partir da ISO oficial do Kubuntu.
# Uso (como root): remaster-iso.sh <iso_base> <iso_saida> <openj-desktop.deb>
set -euo pipefail
ISO_IN="$(readlink -f "$1")"
ISO_OUT="$(readlink -f -m "$2")"
DEB="$(readlink -f "$3")"
AQUI="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-/tmp/openj-work}"

rm -rf "$WORK"
mkdir -p "$WORK/iso" "$WORK/rootfs"

echo ">> Extraindo a ISO base"
xorriso -osirrox on -indev "$ISO_IN" -extract / "$WORK/iso" >/dev/null 2>&1
chmod -R u+rw "$WORK/iso"
echo ">> Conteúdo de casper/:"
ls -la "$WORK/iso/casper"

echo ">> Procurando a camada do sistema que tem o instalador (Calamares)"
ALVO=""
for sq in "$WORK"/iso/casper/*.squashfs; do
    if unsquashfs -l "$sq" etc/calamares 2>/dev/null | grep -q 'settings.conf'; then
        ALVO="$sq"
        break
    fi
done
if [ -z "$ALVO" ]; then
    echo "ERRO: nenhuma squashfs em casper/ tem etc/calamares/settings.conf."
    echo "Mande este log para ajustar o script."
    exit 1
fi
echo ">> Camada escolhida: $ALVO"

COMP="$(unsquashfs -s "$ALVO" | awk '/^Compression/ {print $2}')"
BLOCO="$(unsquashfs -s "$ALVO" | awk '/^Block size/ {print $3}')"
echo ">> Compressão: $COMP, bloco: $BLOCO"

unsquashfs -f -d "$WORK/rootfs" "$ALVO" >/dev/null
echo ">> Aplicando o pacote openj-desktop na sessão live"
dpkg-deb -x "$DEB" "$WORK/rootfs"
# o serviço de primeiro boot só deve rodar no sistema instalado
rm -f "$WORK/rootfs/etc/systemd/system/multi-user.target.wants/openj-firstboot.service"

python3 "$AQUI/edit_calamares.py" "$WORK/rootfs" "$AQUI/calamares"

rm -f "$ALVO"
mksquashfs "$WORK/rootfs" "$ALVO" -comp "$COMP" -b "$BLOCO" -noappend -quiet
if [ -f "${ALVO%.squashfs}.size" ]; then
    du -sb "$WORK/rootfs" | cut -f1 > "${ALVO%.squashfs}.size"
fi
rm -rf "$WORK/rootfs"

echo ">> Colocando o pacote do OpenJ na ISO (/openj)"
mkdir -p "$WORK/iso/openj"
cp "$DEB" "$WORK/iso/openj/openj-desktop.deb"

echo ">> Renomeando entradas do menu de boot"
for cfg in boot/grub/grub.cfg boot/grub/loopback.cfg; do
    if [ -f "$WORK/iso/$cfg" ]; then
        sed -i -E '/^[[:space:]]*menuentry/ s/Kubuntu/OpenJ/g' "$WORK/iso/$cfg"
    fi
done

echo ">> Atualizando md5sum.txt"
(cd "$WORK/iso" && find . -type f ! -name md5sum.txt ! -name boot.catalog -print0 | sort -z | xargs -0 md5sum > md5sum.txt)

echo ">> Lendo a configuração de boot da ISO original"
xorriso -indev "$ISO_IN" -report_el_torito as_mkisofs 2>/dev/null > "$WORK/boot-el.txt"
if grep -qE '^(--grub2-mbr|-isohybrid-mbr|-G )' "$WORK/boot-el.txt"; then
    cp "$WORK/boot-el.txt" "$WORK/boot-args.txt"
else
    # versões antigas do xorriso: a área do sistema (MBR/GPT) vem num relatório separado
    { xorriso -indev "$ISO_IN" -report_system_area as_mkisofs 2>/dev/null; cat "$WORK/boot-el.txt"; } > "$WORK/boot-args.txt"
fi
cat "$WORK/boot-args.txt"

echo ">> Gerando a ISO final"
rm -f "$ISO_OUT"
eval "xorriso -as mkisofs -r -iso-level 3 -J -joliet-long $(cat "$WORK/boot-args.txt" | tr '\n' ' ') -o '$ISO_OUT' '$WORK/iso'"

echo ">> Conferindo o boot da ISO gerada"
xorriso -indev "$ISO_OUT" -report_el_torito plain 2>/dev/null | head -20
ls -lh "$ISO_OUT"
sha256sum "$ISO_OUT"
