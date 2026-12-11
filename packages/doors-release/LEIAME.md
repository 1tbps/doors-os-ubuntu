# doors-release

Identificação do Doors OS: `/usr/lib/os-release` (e o link `/etc/os-release`), `/etc/issue`
e `/etc/issue.net`. Os originais do Ubuntu (pacote `base-files`) ficam desviados para
`*.ubuntu` pelo `dpkg-divert`, então as atualizações do Ubuntu não trocam o nome de volta.

O `ID` continua `ubuntu` para o Discover e o `ubuntu-drivers` reconhecerem o sistema.

Os textos `@NOME_BONITO@`, `@DOORS_VERSION@` etc. são trocados pelo `scripts/build.sh`
(com os valores de `config/doors.env`) antes de empacotar.
