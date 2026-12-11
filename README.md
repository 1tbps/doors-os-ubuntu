# Doors OS — base Ubuntu

Distribuição Linux com KDE Plasma puro sobre o Ubuntu, sucessora do Doors OS base Debian
(repositório `doors-os`, a ser renomeado para `doors-os-debian`).

- Base: versões semestrais do Ubuntu (hoje 26.10 "Stonking Stingray"), só amd64, Secure Boot ligado.
- Versão: número do Ubuntu + codinome de tipo de porta (26.10 **Arco**). Em desenvolvimento: `26.10~devN`.
- KDE Plasma puro, Wayland padrão, BTRFS + Timeshift, sem Snap, Flatpak de fábrica.
- Atualizações só pelo Discover; pacotes próprios no repositório `doors-os-ubuntu-apt`.

As decisões completas estão em [`docs/decisoes.md`](docs/decisoes.md).

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `config/doors.env` | versão, codinome e base do Ubuntu (o único lugar a mudar a cada lançamento) |
| `config/pacotes/` | listas de pacotes: o que instalar e o que remover |
| `config/includes/etc/apt/` | repositórios do Sublime, Chrome e Firefox, e bloqueio do Snap |
| `config/includes/etc/calamares/` | instalador (Calamares), com os opcionais |
| `config/hooks/` | scripts rodados dentro do sistema durante o build, em ordem numérica |
| `config/includes/` | arquivos copiados como estão para dentro do sistema |
| `builder/` | ambiente de build em container (Docker) |
| `.github/workflows/montar-iso.yml` | monta a ISO no GitHub e publica na Release |
| `.github/workflows/publicar-pacotes.yml` | publica os pacotes no repositório APT ([como funciona](docs/repositorio-apt.md)) |
| `scripts/build.sh` | gera a ISO |

## Montar a ISO

**Pelo GitHub (de qualquer lugar, até pelo celular):** aba **Actions** > **Montar ISO** >
**Run workflow**. Uns 40 minutos depois a ISO aparece em **Releases**, dividida em partes de
até 1,9 GB (as instruções para juntar estão na própria Release). Cada envio de mudança no
ramo `main` também monta uma ISO nova (para não montar, escreva [skip ci] na mensagem).

**No Mac (Docker Desktop):** no Terminal, dentro da pasta do repositório:

```
scripts/builder.sh
```

A ISO pronta fica em `~/Projetos/doors-os-ubuntu-isos`.

**Testar:** máquina virtual no UTM com UEFI e Secure Boot (a ISO só dá boot em UEFI).
