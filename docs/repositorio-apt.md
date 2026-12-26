# Repositório de atualizações (APT)

Pacotes próprios do Alpendre OS (identificação, tema, ícones, papéis de parede, Digitação...) em
https://1tbps.github.io/alpendre-os-apt/ (repositório `1tbps/alpendre-os-apt`, GitHub Pages), o mesmo para todas as
versões do Alpendre: `pool/comum` tem os pacotes que servem a todas, `pool/stonking` os só deste Ubuntu
(alpendre-release, alpendre-kwin-*) e `dists/stonking` o índice assinado (comum + stonking).
As máquinas instaladas o recebem pelo pacote `alpendre-release`, que traz a chave
(`/usr/share/keyrings/alpendre-archive-keyring.pgp`) e o `/etc/apt/sources.list.d/alpendre.sources`.
Os demais pacotes vêm dos repositórios oficiais do Ubuntu.

Quem publica aqui:
- **alpendre-componentes** (Digitação, etiqueta, Corporativo, tema, papéis de parede, Plymouth, ícones
  extras, Oh My Bash e os alpendre-kwin-*): **Actions > Publicar componentes** naquele repositório.
  Como mandar uma mudança está no README dele.
- **este repositório**, só o `alpendre-release`: suba `ALPENDRE_VERSION` em `config/alpendre.env`, envie e rode
  **Actions > Publicar alpendre-release**.

A montagem da ISO instala os componentes do APT (`config/pacotes/alpendre.list`), então a ISO sai com o
que estiver publicado. Para testar componentes antes de publicar: gere os .deb com o
`scripts/empacotar.sh` do alpendre-componentes e monte a ISO com `ALPENDRE_DEBS_EXTRA=<pasta>`.
Os alpendre-kwin-* dependem da versão exata do KWin: se o Ubuntu atualizar o Plasma, publique os
componentes de novo antes de montar a ISO (senão ela sai sem cantos arredondados e botões redondos).

**Sem o GitHub** (com a chave no computador e o alpendre-componentes ao lado deste repositório):
`scripts/empacotar-release.sh /tmp/debs` e
`../alpendre-componentes/scripts/apt-publicar.sh ../alpendre-componentes/destinos/ubuntu-26.10.env /tmp/debs --da-distribuicao`
(precisa de `gpg` e `dpkg-scanpackages`; no Mac, `brew install gnupg dpkg`).

## Chave de assinatura

- Impressão digital: `4B8B 9152 8E2E 63E6 027C  F5A8 4DF7 3674 A5A6 FC00`, ed25519, **expira em 24/12/2029** (gerada em 26/12/2026).
- Onde fica: segredo `ALPENDRE_APT_CHAVE` do GitHub (usado pelo workflow) e cópia de reserva no Bitwarden
  (nota segura, com o certificado de revogação). Num computador: `~/.local/share/alpendre-chaves`. **Nunca no git.**
- Os workflows gravam no repositório APT com uma chave SSH só para isso (segredo `ALPENDRE_APT_DEPLOY_KEY`,
  deploy key com escrita no `alpendre-os-apt`). Os dois segredos ficam neste repositório e no
  alpendre-componentes.
- Renovar antes de expirar: `gpg --homedir ~/.local/share/alpendre-chaves/gnupg --quick-set-expire <fpr> 3y`,
  copiar o `.pgp` novo para `packages/alpendre-release/raiz/usr/share/keyrings/`, atualizar o segredo
  `ALPENDRE_APT_CHAVE`, subir a versão e publicar.
- Em caso de vazamento: publicar a revogação, gerar chave nova e distribuí-la num `alpendre-release`
  assinado ainda com a antiga (se ela continuar confiável); senão, a chave nova vai à mão nas máquinas.

## Chave do GitHub CLI

O `alpendre-release` traz também o repositório do GitHub CLI (`gh`) e a chave publicada pelo GitHub em
https://cli.github.com/packages/githubcli-archive-keyring.gpg (cópia em
`packages/alpendre-release/raiz/usr/share/keyrings/githubcli-archive-keyring.gpg`, conferida em 13/12/2026).
Ela tem duas chaves: `7F38 BBB5 9D06 4DBC B3D8  4D72 5612 B364 6231 3325`, sem validade, que é a que
assina hoje, e a antiga `2C61 0620 1985 B60E 6C7A  C873 23F3 D4EA 7571 6059`, vencida em 05/09/2026.
Se o GitHub trocar a chave, baixe a nova para o mesmo lugar, suba a versão e publique.
