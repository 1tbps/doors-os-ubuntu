#!/usr/bin/env python3
# Doors OS: instala os opcionais marcados na tela "Opcionais".
#
# A tela (netinstall) só guarda os pacotes escolhidos. Aqui eles viram os grupos de
# /usr/lib/doors/opcionais (com só parte dos pacotes, "terminal:git,htop"), e a internet
# é verificada de novo, na hora de instalar (a pessoa pode ter conectado depois da
# primeira tela). Sem internet, as escolhas ficam anotadas e o "Programas opcionais"
# instala depois. Quem faz o trabalho é /usr/lib/doors/opcionais, dentro do sistema novo.
import urllib.request

import libcalamares

GRUPOS = {
    "digitacao": ['doors-digitacao'],
    "nvidia": ['nvidia-driver'],
    "fontes-ms": ['ttf-mscorefonts-installer'],
    "corporativo": ['doors-corporativo'],
    "onlyoffice": ['onlyoffice-desktopeditors'],
    "anydesk": ['anydesk'],
    "remmina": ['remmina'],
    "thincast": ['thincast'],
    "steam": ['steam'],
    "epic": ['epic-games-launcher'],
    "jogos": ['gamemode', 'mangohud', 'protonup-qt'],
    "terminal": ['git', 'curl', 'htop', 'tmux', 'vim', 'fzf', 'ripgrep', 'bat'],
    "rede": ['nmap', 'tcpdump', 'traceroute', 'bind9-dnsutils', 'whois'],
    "dev": ['python3-pip', 'nodejs', 'npm', 'build-essential'],
}
JA_VEM = {"digitacao", "corporativo"}   # já vêm instalados; se desmarcados, são removidos
SCRIPT = "/usr/lib/doors/opcionais"


def pretty_name():
    return "Programas opcionais"


def escolhidos():
    pacotes = set()
    for op in libcalamares.globalstorage.value("packageOperations") or []:
        for chave in ("install", "try_install"):
            for item in op.get(chave, []) or []:
                pacotes.add(item.get("package", "") if isinstance(item, dict) else str(item))
    ids = []
    for gid, todos in GRUPOS.items():
        marcados = [p for p in todos if p in pacotes]
        if not marcados:
            continue
        ids.append(gid if len(marcados) == len(todos) else gid + ":" + ",".join(marcados))
    return ids


def tem_internet():
    for url in ("https://networkcheck.kde.org", "http://connectivity-check.ubuntu.com",
                "https://www.google.com"):
        try:
            with urllib.request.urlopen(url, timeout=8) as r:
                if 200 <= r.status < 400:
                    return True
        except Exception as e:
            libcalamares.utils.debug("Sem resposta de {}: {}".format(url, e))
    return False


def run():
    ids = escolhidos()
    libcalamares.utils.debug("Opcionais escolhidos: {}".format(ids))
    grupos = {i.split(":")[0] for i in ids}
    for i in sorted(JA_VEM - grupos):
        libcalamares.utils.target_env_call([SCRIPT, "remover", i])
    baixar = [i for i in ids if i.split(":")[0] not in JA_VEM]
    if not baixar:
        return None
    libcalamares.job.setprogress(0.1)
    if not tem_internet():
        libcalamares.utils.warning("Sem internet: opcionais ficam para o 'Programas opcionais'")
        libcalamares.utils.target_env_call([SCRIPT, "guardar"] + baixar)
        return None
    total = len(baixar)
    for n, i in enumerate(baixar):
        r = libcalamares.utils.target_env_call([SCRIPT, "instalar", i])
        if r != 0:
            libcalamares.utils.warning("Opcional {} ficou pendente (código {})".format(i, r))
        libcalamares.job.setprogress(0.1 + 0.9 * (n + 1) / total)
    return None
