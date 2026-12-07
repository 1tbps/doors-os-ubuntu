#!/usr/bin/env python3
# Doors OS: instala os opcionais marcados na tela "Opcionais".
#
# A tela (netinstall) só guarda as escolhas, como "doors:onlyoffice". Aqui a internet
# é verificada de novo, na hora de instalar (a pessoa pode ter conectado depois da
# primeira tela). Sem internet, as escolhas ficam anotadas e o "Instalar o que faltou"
# instala depois. Quem faz o trabalho é /usr/lib/doors/opcionais, dentro do sistema novo.
import urllib.request

import libcalamares

PREFIXO = "doors:"
JA_VEM = {"digitacao"}           # já vem instalado; se desmarcado, é removido
SCRIPT = "/usr/lib/doors/opcionais"


def pretty_name():
    return "Programas opcionais"


def escolhidos():
    ids = []
    for op in libcalamares.globalstorage.value("packageOperations") or []:
        for chave in ("install", "try_install"):
            for item in op.get(chave, []) or []:
                nome = item.get("package", "") if isinstance(item, dict) else str(item)
                if nome.startswith(PREFIXO) and nome[len(PREFIXO):] not in ids:
                    ids.append(nome[len(PREFIXO):])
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
    for i in sorted(JA_VEM - set(ids)):
        libcalamares.utils.target_env_call([SCRIPT, "remover", i])
    baixar = [i for i in ids if i not in JA_VEM]
    if not baixar:
        return None
    libcalamares.job.setprogress(0.1)
    if not tem_internet():
        libcalamares.utils.warning("Sem internet: opcionais ficam para o 'Instalar o que faltou'")
        libcalamares.utils.target_env_call([SCRIPT, "guardar"] + baixar)
        return None
    total = len(baixar)
    for n, i in enumerate(baixar):
        r = libcalamares.utils.target_env_call([SCRIPT, "instalar", i])
        if r != 0:
            libcalamares.utils.warning("Opcional {} ficou pendente (código {})".format(i, r))
        libcalamares.job.setprogress(0.1 + 0.9 * (n + 1) / total)
    return None
