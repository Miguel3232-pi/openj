#!/usr/bin/env bash
# Baixa a ISO oficial do Kubuntu (a mais nova do 26.04) e confere o SHA256.
set -euo pipefail
OUT="${1:-base.iso}"
CANDIDATOS=(
    "${KUBUNTU_BASE_URL:-}"
    "https://cdimage.ubuntu.com/kubuntu/releases/resolute/release"
    "https://cdimage.ubuntu.com/kubuntu/releases/26.04/release"
)
for base in "${CANDIDATOS[@]}"; do
    [ -z "$base" ] && continue
    base="${base%/}"
    echo ">> Tentando $base"
    lista="$(curl -fsSL "$base/" 2>/dev/null || true)"
    nome="$(printf '%s' "$lista" | grep -oE 'kubuntu-[0-9.]+-desktop-amd64\.iso' | sort -uV | tail -1 || true)"
    [ -z "$nome" ] && continue
    echo ">> Baixando $nome"
    curl -fL --retry 3 -o "$OUT" "$base/$nome"
    esperado="$(curl -fsSL "$base/SHA256SUMS" | grep -E "[ *]${nome}\$" | awk '{print $1}')"
    if [ -z "$esperado" ]; then echo "ERRO: não achei o SHA256 de $nome"; exit 1; fi
    echo "$esperado  $OUT" | sha256sum -c -
    exit 0
done
echo "ERRO: não achei a ISO do Kubuntu. Defina KUBUNTU_BASE_URL com a pasta que tem a ISO."
exit 1
