Doors OS - Base Ubuntu: distribuição Linux própria do Fernando, sucessora do Doors OS base Debian.

Regras de trabalho
- Responder sempre em português, uma resposta por vez.
- Testes em VM só depois de juntar um lote razoável de alterações.

Base
- Acompanha as versões semestrais do Ubuntu (hoje 26.10). Só amd64, kernel padrão do Ubuntu, Secure Boot ligado.
- Versão: mesmo número do Ubuntu + codinome de tipos de porta em ordem alfabética (26.10 Arco, 27.04 Báscula...). Em desenvolvimento: "26.10 Arco dev N" (pacotes 26.10~devN). Depois do final: 26.10.1, 26.10.2...
- Repositórios: doors-os-ubuntu (código da distribuição), doors-componentes (peças comuns às versões do Doors: Digitação, etiquetas Linux e Windows, Corporativo, tema, papéis de parede, arte...) e doors-apt (pacotes de todas as versões do Doors, GitHub Pages: pool/comum para o que serve a todas, pool/<suíte> para o de cada distribuição; substitui o doors-os-ubuntu-apt). Os componentes chegam à ISO e às máquinas pelo APT; cada pacote tem versão própria, por data.
- O Doors Debian antigo (doors-os e doors-os-apt) será apagado; o Doors Debian será recriado do zero e usará os mesmos componentes. Histórico guardado num git bundle.
- Só do Ubuntu 26.04 em diante; nada de compatibilidade com versões antigas.
- Doors Digitação em Python + Qt 6 para todas as versões (a versão Rust/GTK4 fica só no histórico).

Sistema
- KDE Plasma puro, sem apps de outros ambientes; apps GTK do Doors convertidos para Qt/kdialog.
- Wayland padrão; sessão X11 opcional enquanto o KDE oferecer. Acesso remoto pelo KRDP.
- BTRFS (@ e @home) com Timeshift; snapshot automático antes de atualizações apt; frequência definida pelo usuário.
- Sem Snap. Flatpak + Flathub de fábrica. Navegadores em .deb: Google Chrome (padrão, repositório do Google) e Firefox (repositório oficial da Mozilla). Flatpak não por causa do token do certificado. Editor só o Sublime Text.
- Atualizações e troca de versão só pelo Discover.
- Teclados ABNT2 e EUA internacional com teclas mortas. zram, impressoras e Bluetooth ativos.

Instalador (Calamares)
- Grupos opcionais: NVIDIA proprietário, codecs, fontes Microsoft, Corporativo (domínio, pasta do scanner, VPN SSTP, SSH) e os itens do Guia Ubuntu REDE.SP.

Visual
- Aparência controlada só pelas Configurações do KDE (sem o Doors Aparência).
- Global Themes completos Doors Claro e Doors Escuro, com transparência regulável (efeitos Transparência e Desfoque, painel translúcido).
- Cantos arredondados com borda sólida na cor de destaque na janela ativa e cinza médio, mesma espessura, nas inativas. Sem sombras.
- Papéis de parede do Doors Debian junto com os do KDE. App de boas-vindas no primeiro login.

Reaproveitar do Doors Debian antigo só o que for compatível com Ubuntu/KDE, e do Guia Ubuntu REDE.SP (artefato) o que não for específico do trabalho.
