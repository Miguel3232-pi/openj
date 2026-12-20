#!/usr/bin/env python3
"""Ajusta o instalador (Calamares) dentro do sistema live extraído.
Uso: edit_calamares.py <pasta_do_rootfs> <pasta_com_logo.png_welcome.png_show.qml>"""
import os
import shutil
import sys

import yaml


def carregar(caminho):
    with open(caminho, encoding="utf-8") as f:
        return yaml.safe_load(f) or {}


def salvar(caminho, dados):
    with open(caminho, "w", encoding="utf-8") as f:
        f.write("---\n")
        yaml.safe_dump(dados, f, allow_unicode=True, sort_keys=False, default_flow_style=False)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    raiz, recursos = sys.argv[1], sys.argv[2]
    caminho_settings = os.path.join(raiz, "etc/calamares/settings.conf")
    if not os.path.exists(caminho_settings):
        sys.exit(f"ERRO: {caminho_settings} não existe")
    s = carregar(caminho_settings)

    # 1) branding "openj" (usa o branding atual como molde)
    base = os.path.join(raiz, "usr/share/calamares/branding")
    antigo = s.get("branding", "")
    novo = os.path.join(base, "openj")
    if os.path.isdir(novo):
        shutil.rmtree(novo)
    molde = os.path.join(base, antigo) if antigo else ""
    if molde and os.path.isdir(molde):
        shutil.copytree(molde, novo, symlinks=True)
        print(f"Branding copiado de '{antigo}'.")
    else:
        os.makedirs(novo)
        print("AVISO: branding molde não encontrado; usando um mínimo.")
    for nome in ("logo.png", "welcome.png", "show.qml"):
        shutil.copy(os.path.join(recursos, nome), os.path.join(novo, nome))

    caminho_desc = os.path.join(novo, "branding.desc")
    desc = carregar(caminho_desc) if os.path.exists(caminho_desc) else {}
    desc["componentName"] = "openj"
    textos = desc.get("strings") or {}
    textos.update({
        "productName": "OpenJ", "shortProductName": "OpenJ",
        "version": "1.0", "shortVersion": "1.0",
        "versionedName": "OpenJ 1.0", "shortVersionedName": "OpenJ 1.0",
        "bootloaderEntryName": "OpenJ",
    })
    for chave in ("productUrl", "supportUrl", "knownIssuesUrl", "releaseNotesUrl"):
        textos.setdefault(chave, "https://github.com/")
    desc["strings"] = textos
    imagens = desc.get("images") or {}
    imagens.update({"productLogo": "logo.png", "productIcon": "logo.png", "productWelcome": "welcome.png"})
    desc["images"] = imagens
    desc["slideshow"] = "show.qml"
    desc["slideshowAPI"] = 2
    estilo = desc.get("style") or {}
    estilo.update({"sidebarBackground": "#2a1458", "sidebarText": "#ffffff", "sidebarTextSelect": "#b794ff"})
    desc["style"] = estilo
    salvar(caminho_desc, desc)

    # 2) módulo que instala o OpenJ no sistema novo
    modulos = os.path.join(raiz, "etc/calamares/modules")
    os.makedirs(modulos, exist_ok=True)
    with open(os.path.join(modulos, "shellprocess_openj_install.conf"), "w", encoding="utf-8") as f:
        f.write('---\ndontChroot: true\ntimeout: 900\nscript:\n'
                '  - "/usr/lib/openj/install-to-target.sh @@ROOT@@"\n')

    s["branding"] = "openj"
    instancias = s.get("instances") or []
    if not any(i.get("id") == "openj_install" for i in instancias):
        instancias.append({"id": "openj_install", "module": "shellprocess",
                           "config": "shellprocess_openj_install.conf"})
    s["instances"] = instancias

    colocado = False
    for etapa in s.get("sequence", []):
        if isinstance(etapa, dict) and "exec" in etapa:
            lista = etapa["exec"]
            if "shellprocess@openj_install" not in lista:
                if "users" in lista:
                    pos = lista.index("users") + 1
                elif "bootloader" in lista:
                    pos = lista.index("bootloader")
                else:
                    pos = len(lista)
                lista.insert(pos, "shellprocess@openj_install")
            colocado = True
            break
    if not colocado:
        sys.exit("ERRO: não achei a lista 'exec' em settings.conf")
    salvar(caminho_settings, s)

    # 3) usuário: entrar direto (sem senha) por padrão e permitir senha simples
    caminho_users = os.path.join(modulos, "users.conf")
    if os.path.exists(caminho_users):
        u = carregar(caminho_users)
        u["doAutologin"] = True
        u["allowWeakPasswords"] = True
        u["allowWeakPasswordsDefault"] = True
        req = u.get("passwordRequirements") or {}
        req["minLength"] = -1
        req.setdefault("maxLength", -1)
        u["passwordRequirements"] = req
        salvar(caminho_users, u)
        print("users.conf ajustado.")
    else:
        print("AVISO: users.conf não existe; autologin não configurado.")
    print("Calamares ajustado.")


if __name__ == "__main__":
    main()
