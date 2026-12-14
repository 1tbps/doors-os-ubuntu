# Repositório de atualizações (APT)

Pacotes próprios do Doors OS (identificação, tema, ícones, papéis de parede, Digitação...) em
https://1tbps.github.io/doors-os-apt/ (repositório `1tbps/doors-os-apt`, GitHub Pages), o mesmo para todas as
versões do Doors: `pool/comum` tem os pacotes que servem a todas, `pool/stonking` os só deste Ubuntu
(doors-release, doors-kwin-*) e `dists/stonking` o índice assinado (comum + stonking).
As máquinas instaladas o recebem pelo pacote `doors-release`, que traz a chave
(`/usr/share/keyrings/doors-archive-keyring.pgp`) e o `/etc/apt/sources.list.d/doors.sources`.
Os demais pacotes vêm dos repositórios oficiais do Ubuntu.

Quem publica aqui:
- **doors-componentes** (Digitação, etiqueta, Corporativo, tema, papéis de parede, Plymouth, ícones
  extras, Oh My Bash e os doors-kwin-*): **Actions > Publicar componentes** naquele repositório.
  Como mandar uma mudança está no README dele.
- **este repositório**, só o `doors-release`: suba `DOORS_VERSION` em `config/doors.env`, envie e rode
  **Actions > Publicar doors-release**.

A montagem da ISO instala os componentes do APT (`config/pacotes/doors.list`), então a ISO sai com o
que estiver publicado. Para testar componentes antes de publicar: gere os .deb com o
`scripts/empacotar.sh` do doors-componentes e monte a ISO com `DOORS_DEBS_EXTRA=<pasta>`.
Os doors-kwin-* dependem da versão exata do KWin: se o Ubuntu atualizar o Plasma, publique os
componentes de novo antes de montar a ISO (senão ela sai sem cantos arredondados e botões redondos).

**Sem o GitHub** (com a chave no computador e o doors-componentes ao lado deste repositório):
`scripts/empacotar-release.sh /tmp/debs` e
`../doors-componentes/scripts/apt-publicar.sh ../doors-componentes/destinos/ubuntu-26.10.env /tmp/debs --da-distribuicao`
(precisa de `gpg` e `dpkg-scanpackages`; no Mac, `brew install gnupg dpkg`).

## Chave de assinatura

- Impressão digital: `1771 8F1E 1390 372C C6F3  BFD9 DB8C B1C4 B214 0324`, ed25519, **expira em 10/12/2029** (gerada em 11/12/2026).
- Onde fica: segredo `DOORS_APT_CHAVE` do GitHub (usado pelo workflow) e cópia de reserva no Bitwarden
  (nota segura, com o certificado de revogação). Num computador: `~/.local/share/doors-chaves`. **Nunca no git.**
- Os workflows gravam no repositório APT com uma chave SSH só para isso (segredo `DOORS_APT_DEPLOY_KEY`,
  deploy key com escrita no `doors-os-apt`). Os dois segredos ficam neste repositório e no
  doors-componentes.
- Renovar antes de expirar: `gpg --homedir ~/.local/share/doors-chaves/gnupg --quick-set-expire <fpr> 3y`,
  copiar o `.pgp` novo para `packages/doors-release/raiz/usr/share/keyrings/`, atualizar o segredo
  `DOORS_APT_CHAVE`, subir a versão e publicar.
- Em caso de vazamento: publicar a revogação, gerar chave nova e distribuí-la num `doors-release`
  assinado ainda com a antiga (se ela continuar confiável); senão, a chave nova vai à mão nas máquinas.

## Chave do GitHub CLI

O `doors-release` traz também o repositório do GitHub CLI (`gh`) e a chave publicada pelo GitHub em
https://cli.github.com/packages/githubcli-archive-keyring.gpg (cópia em
`packages/doors-release/raiz/usr/share/keyrings/githubcli-archive-keyring.gpg`, conferida em 13/12/2026).
Ela tem duas chaves: `7F38 BBB5 9D06 4DBC B3D8  4D72 5612 B364 6231 3325`, sem validade, que é a que
assina hoje, e a antiga `2C61 0620 1985 B60E 6C7A  C873 23F3 D4EA 7571 6059`, vencida em 05/09/2026.
Se o GitHub trocar a chave, baixe a nova para o mesmo lugar, suba a versão e publique.
