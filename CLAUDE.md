# Doors OS: regras para quem mexe neste repositório

- Responder sempre em português.
- **Toda correção feita aqui deve ser feita também no `doors-os-debian`, e vice-versa, no mesmo trabalho.**
  - Se a correção é de um componente comum (Digitação, etiqueta, tema, papéis de parede, Corporativo...),
    ela vai para o `doors-componentes`, que serve às duas distribuições de uma vez.
  - Se é da distribuição (config/, scripts/, packages/doors-release), aplique nas duas, respeitando as
    diferenças de base:

    | Ubuntu (`doors-os-ubuntu`) | Debian (`doors-os-debian`) |
    |---|---|
    | casper: `/casper`, `boot=casper`, `/cdrom` | live-boot: `/live`, `boot=live`, `/run/live/medium` |
    | `UBUNTU_VERSION`, `UBUNTU_SUITE` (stonking) | `DEBIAN_VERSION`, `DEBIAN_SUITE` (forky) |
    | netplan, bloqueio do Snap | não existem |
    | `ubuntu-drivers` (NVIDIA) | `nvidia-driver` do non-free |
    | hplip, printer-driver-all, network-manager-sstp | fora do testing por enquanto |

  - No fim, diga o que foi aplicado em cada uma e o que não se aplicava (e por quê).
- O que é de uma área de trabalho fica em `config/edicoes/<edição>` (hoje só `kde`).
- Commits que não devem montar ISO levam `[skip ci]` na mensagem.
- Decisões completas: `docs/decisoes.md`.
