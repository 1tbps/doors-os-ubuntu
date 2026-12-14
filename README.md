# Doors OS — base Ubuntu

Distribuição Linux com KDE Plasma puro sobre o Ubuntu, sucessora do Doors OS base Debian
(repositório `doors-os`, a ser renomeado para `doors-os-debian`).

- Base: versões semestrais do Ubuntu (hoje 26.10 "Stonking Stingray"), só amd64, Secure Boot ligado.
- Versão: número do Ubuntu + codinome de tipo de porta (26.10 **Arco**). Em desenvolvimento: `26.10~devN`.
- KDE Plasma puro, Wayland padrão, BTRFS + Timeshift, sem Snap, Flatpak de fábrica.
- Atualizações só pelo Discover; pacotes próprios no repositório APT único do Doors, `doors-os-apt`
  (uma pasta por distribuição).
- Os componentes comuns às versões do Doors (Digitação, etiqueta, tema, papéis de parede,
  Corporativo...) ficam no repositório [doors-componentes](https://github.com/1tbps/doors-componentes)
  e chegam à ISO e às máquinas pelo APT. Aqui fica só o que é desta distribuição.

As decisões completas estão em [`docs/decisoes.md`](docs/decisoes.md).

## Telas

Doors OS 26.10 Arco dev 15, na sessão ao vivo do pendrive (máquina virtual, 1920×1080). O papel de parede
muda a cada vez que o pendrive liga.

| | |
|---|---|
| ![Área de trabalho](docs/telas/02-area-de-trabalho.png) | ![Menu Iniciar](docs/telas/03-menu.png) |
| Área de trabalho | Menu Iniciar |
| ![Arquivos (Dolphin)](docs/telas/04-arquivos.png) | ![Terminal com o fastfetch](docs/telas/05-terminal.png) |
| Arquivos (Dolphin) | Terminal com o fastfetch |
| ![Instalador](docs/telas/06-instalador.png) | ![Tela de inicialização](docs/telas/01-inicializacao.png) |
| Instalador | Tela de inicialização |

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `config/doors.env` | versão, codinome e base do Ubuntu (o único lugar a mudar a cada lançamento) |
| `config/pacotes/` | listas de pacotes comuns a todas as edições: o que instalar e o que remover |
| `config/includes/etc/apt/` | repositórios do Sublime, Chrome e Firefox, e bloqueio do Snap |
| `config/includes/etc/calamares/` | instalador (Calamares), com os opcionais |
| `config/hooks/` | scripts comuns rodados dentro do sistema durante o build, em ordem numérica |
| `config/edicoes/<edição>/` | o que é de cada área de trabalho (hoje só `kde`): `edicao.env`, `pacotes.list`, `doors.list`, `doors-se-houver.list`, `includes/` e `hooks/` (rodados depois dos comuns) |
| `config/includes/` | arquivos copiados como estão para dentro do sistema |
| `builder/` | ambiente de build em container (Docker) |
| `.github/workflows/montar-iso.yml` | monta a ISO no GitHub e publica na Release |
| `config/pacotes/doors.list` | componentes do Doors comuns a todas as edições (vêm do APT do Doors) |
| `packages/doors-release` | identificação do sistema e repositório de atualizações |
| `.github/workflows/publicar-pacotes.yml` | publica o doors-release no repositório APT ([como funciona](docs/repositorio-apt.md)) |
| `scripts/build.sh [edição]` | gera a ISO (padrão: `kde`) |

### Nova edição (GNOME, XFCE, Cinnamon...)

Crie `config/edicoes/<nome>/` com `edicao.env` (`EDICAO_NOME="..."`) e o que for daquela área de
trabalho: `pacotes.list` (ambiente, tela de login), `doors.list` (componentes dela), `includes/` e `hooks/`
(tela de login e sessão, como em `edicoes/kde/hooks/0700-sessao-kde.chroot`). Acrescente o nome às
opções do `.github/workflows/montar-iso.yml`. A ISO sai como `doors-os-<versão>-<edição>-amd64.iso`.

## Montar a ISO

**Pelo GitHub (de qualquer lugar, até pelo celular):** aba **Actions** > **Montar ISO** >
**Run workflow**. Uns 40 minutos depois a ISO aparece em **Releases**, dividida em partes de
até 1,9 GB (as instruções para juntar estão na própria Release). Cada envio de mudança no
ramo `main` também monta uma ISO nova (para não montar, escreva [skip ci] na mensagem).
