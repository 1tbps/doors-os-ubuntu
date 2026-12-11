# Repositório de atualizações (APT)

Pacotes próprios do Doors OS (identificação, tema, ícones, papéis de parede, Digitação...) em
https://1tbps.github.io/doors-os-ubuntu-apt/ (repositório `1tbps/doors-os-ubuntu-apt`, GitHub Pages).
As máquinas instaladas o recebem pelo pacote `doors-release`, que traz a chave
(`/usr/share/keyrings/doors-archive-keyring.pgp`) e o `/etc/apt/sources.list.d/doors.sources`.
Os demais pacotes vêm dos repositórios oficiais do Ubuntu.

## Publicar uma atualização

1. Mude os arquivos em `packages/`.
2. **Suba a versão**: `DOORS_VERSION` em `config/doors.env` (pacotes do sistema) ou uma entrada nova
   em `packages/doors-digitacao/debian/changelog`. Com a mesma versão, as máquinas não atualizam.
3. Envie para o GitHub e rode **Actions > Publicar pacotes > Run workflow**.
   Uns minutos depois os pacotes estão no repositório; as máquinas recebem pelo Discover.

Os `doors-kwin-*` são compilados dentro do sistema pelo `scripts/build.sh` e ainda não são publicados.

**Sem o GitHub** (com a chave no computador): `scripts/empacotar-pacotes.sh /tmp/debs` e
`scripts/apt-publicar.sh /tmp/debs` (precisa de `gpg` e `dpkg-scanpackages`; no Mac, `brew install gnupg dpkg`).

## Chave de assinatura

- Impressão digital: `0F72 82E3 DC4F 1118 4AAB  EAC0 E528 BFDE 1176 F732`, ed25519, **expira em 10/12/2029**.
- Onde fica: segredo `DOORS_APT_CHAVE` do GitHub (usado pelo workflow) e cópia de reserva no Bitwarden
  (nota segura, com o certificado de revogação). Num computador: `~/.local/share/doors-chaves`. **Nunca no git.**
- O workflow grava no repositório APT com uma chave SSH só para isso (segredo `DOORS_APT_DEPLOY_KEY`,
  deploy key com escrita no `doors-os-ubuntu-apt`).
- Renovar antes de expirar: `gpg --homedir ~/.local/share/doors-chaves/gnupg --quick-set-expire <fpr> 3y`,
  copiar o `.pgp` novo para `packages/doors-release/raiz/usr/share/keyrings/`, atualizar o segredo
  `DOORS_APT_CHAVE`, subir a versão e publicar.
- Em caso de vazamento: publicar a revogação, gerar chave nova e distribuí-la num `doors-release`
  assinado ainda com a antiga (se ela continuar confiável); senão, a chave nova vai à mão nas máquinas.
