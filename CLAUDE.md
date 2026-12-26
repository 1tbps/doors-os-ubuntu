# Alpendre OS: regras para quem mexe neste repositório

- Responder sempre em português.
- **Toda correção feita aqui deve ser feita também no `alpendre-os-debian` e no `alpendre-os-pop`, e vice-versa, no mesmo trabalho.**
  O `alpendre-os-pop` (COSMIC, Ubuntu 26.04 + Pop!_OS) tem a sua tabela de diferenças no CLAUDE.md dele: o que é
  do KDE (tema, alpendre-kwin-*, Calamares) não se aplica a ele.
  - Se a correção é de um componente comum (Digitação, etiqueta, tema, papéis de parede, Corporativo...),
    ela vai para o `alpendre-componentes`, que serve a todas as distribuições de uma vez.
  - Se é da distribuição (config/, scripts/, packages/alpendre-release), aplique nas duas, respeitando as
    diferenças de base:

    | Ubuntu (`alpendre-os-ubuntu`) | Debian (`alpendre-os-debian`) |
    |---|---|
    | casper: `/casper`, `boot=casper`, `/cdrom` | live-boot: `/live`, `boot=live`, `/run/live/medium` |
    | `UBUNTU_VERSION`, `UBUNTU_SUITE` (stonking) | `DEBIAN_VERSION`, `DEBIAN_SUITE` (forky) |
    | netplan, bloqueio do Snap | não existem |
    | `ubuntu-drivers` (NVIDIA) | `nvidia-driver` do non-free |
    | hplip, printer-driver-all, network-manager-sstp | fora do testing por enquanto |

  - No fim, diga o que foi aplicado em cada uma e o que não se aplicava (e por quê).
- O que é de uma área de trabalho fica em `config/edicoes/<edição>` (hoje só `kde`).
- A ISO só é montada quando o Fernando manda (Actions > Montar ISO > Run workflow); mesclar no main
  não monta nada. Os workflows de publicar também são só manuais.
- Decisões completas: `docs/decisoes.md`.
