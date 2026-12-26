# alpendre-release

Identificação do Alpendre OS: `/usr/lib/os-release` (e o link `/etc/os-release`), `/etc/issue`
e `/etc/issue.net`. Os originais do Ubuntu (pacote `base-files`) ficam desviados para
`*.ubuntu` pelo `dpkg-divert`, então as atualizações do Ubuntu não trocam o nome de volta.

O `ID` continua `ubuntu` para o Discover e o `ubuntu-drivers` reconhecerem o sistema.

Traz ainda o repositório oficial do GitHub CLI (`/etc/apt/sources.list.d/github-cli.sources`) e a
chave dele (`/usr/share/keyrings/githubcli-archive-keyring.gpg`), para o `apt install gh` funcionar:
o `gh` não está no Debian testing e, no Ubuntu, está numa versão antiga. Se a máquina já tinha o
`github-cli.list` posto à mão, o `postinst` desliga as linhas dele (o mesmo repositório com outra
chave faz o `apt update` dar erro).

Os textos `@NOME_BONITO@`, `@ALPENDRE_VERSION@` etc. são trocados pelo `scripts/build.sh`
(com os valores de `config/alpendre.env`) antes de empacotar.
