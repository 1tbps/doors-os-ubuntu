Alpendre OS - Base Ubuntu: distribuição Linux própria do Fernando, sucessora do Alpendre OS base Debian.

Regras de trabalho
- Responder sempre em português, uma resposta por vez.
- Testes em VM só depois de juntar um lote razoável de alterações.
- Toda correção feita aqui vale também para o alpendre-os-debian e o alpendre-os-pop (e vice-versa), no mesmo trabalho: o que for comum vai para o alpendre-componentes; o que for da distribuição, em todas, respeitando as diferenças de base (veja CLAUDE.md).

Base
- Acompanha as versões semestrais do Ubuntu (hoje 26.10). Só amd64, kernel padrão do Ubuntu, Secure Boot ligado.
- Versão: mesmo número do Ubuntu + codinome de tipos de porta em ordem alfabética (26.10 Arco, 27.04 Báscula...). A mesma lista do Alpendre base Debian, mas cada distribuição anda no seu ritmo (o codinome não precisa coincidir entre elas). Em desenvolvimento: "26.10 Arco dev N" (pacotes 26.10~devN). Depois do final: 26.10.1, 26.10.2...
- Repositórios: alpendre-os-ubuntu (código da distribuição), alpendre-componentes (peças comuns às versões do Alpendre: Digitação, etiquetas Linux e Windows, Corporativo, tema, papéis de parede, arte...) alpendre-os-apt (pacotes das duas distribuições, GitHub Pages: pool/comum para o que serve a todas, pool/<suíte> para o de cada uma) alpendre-os-debian e alpendre-os-pop (a versão COSMIC, base Pop!_OS 26.04, decidida em 13/12/2026). Só esses cinco: nada de repositórios antigos guardados apontando para outros. Os componentes chegam à ISO e às máquinas pelo APT; cada pacote tem versão própria, por data.
- Apagados: alpendre-os (Alpendre Debian antigo; histórico guardado num git bundle) e alpendre-os-ubuntu-apt. O alpendre-os-apt é recriado vazio com o mesmo nome (o antigo era do Debian, com outra chave). O Alpendre Debian será recriado do zero no alpendre-os-debian, usando os mesmos componentes.
- Só do Ubuntu 26.04 em diante; nada de compatibilidade com versões antigas.
- Alpendre Digitação em Python + Qt 6 para todas as versões (a versão Rust/GTK4 fica só no histórico).

Sistema
- KDE Plasma puro, sem apps de outros ambientes; apps GTK do Alpendre convertidos para Qt/kdialog.
- Wayland padrão; sessão X11 instalada enquanto o KDE oferecer (a 26.10 é a última com X11).
- Acesso remoto: xrdp na sessão X11 (aceita usuários do domínio) e RustDesk/AnyDesk para acesso sem ninguém; o KRDP vem instalado e substitui o xrdp quando a base tiver Plasma 6.9 + Plasma Login Manager com login remoto (bugs KDE 481912 e 527191).
- BTRFS (@ e @home) com Timeshift; snapshot automático antes de atualizações apt; frequência definida pelo usuário.
- Sem Snap. Flatpak + Flathub de fábrica. Navegadores em .deb: Google Chrome (padrão, repositório do Google) e Firefox (repositório oficial da Mozilla). Flatpak não por causa do token do certificado. Editor só o Sublime Text.
- Atualizações e troca de versão só pelo Discover.
- Teclados ABNT2 e EUA internacional com teclas mortas. zram, impressoras e Bluetooth ativos.

Instalador (Calamares)
- Sessão ao vivo (pendrive): usuário alpendreos, senha temporária alpendreos e nome "Alpendre OS", iguais nas três distribuições (decidido em 18/12/2026; usuário em /etc/casper.conf, senha pelo alpendre-senha-ao-vivo.service, que roda só no pendrive). Antes: usuário alpendre (casper; o casper deixava a senha vazia).
- Grupos opcionais: NVIDIA proprietário, codecs, fontes Microsoft, Corporativo (domínio, pasta do scanner, VPN SSTP, SSH), Thincast (Área de Trabalho Remota pelo Flathub, desde 17/12/2026; o Remmina vem de fábrica, com os plugins, desde 18/12/2026) e os itens do Guia Ubuntu REDE.SP.
- Entrada de boot na placa-mãe: "Alpendre OS (Debian)" e "Alpendre OS (Ubuntu)" (decidido em 12/12/2026), gravada pelo /usr/lib/alpendre/efi-nome depois do GRUB; o mesmo nome no BOOTX64.CSV do shim, regravado depois de cada apt. Pela variante e não pela versão, porque a entrada é gravada uma vez só e a versão muda nas atualizações. As atualizações do GRUB não mexem mais na placa-mãe (grub2/update_nvram false). A entrada "Alpendre OS", que o grub-install do Ubuntu 26.10 e do Debian grava com o nome do sistema, é apagada junto (23/12/2026): sem isso o Alpendre aparecia duas vezes.
- Menu do GRUB só com dual boot (decidido em 18/12/2026, como no Alpendre Pop, onde o menu fica escondido): o /etc/default/grub.d/99-alpendre-tema.cfg roda o os-prober a cada update-grub; com outro sistema no computador, menu visível por 5 segundos; só com o Alpendre, escondido (GRUB_TIMEOUT_STYLE=hidden, GRUB_TIMEOUT=0; abre segurando Shift ou Esc).
- Menu do GRUB com o tema do Alpendre (pacote alpendre-grub-tema, do alpendre-componentes; decidido em 12/12/2026): fundo Túnel subterrâneo antigo, menu à esquerda num painel escuro com desfoque, seleção em âmbar, textos em português e ícones por sistema (distro-grub-themes, GPL-3.0). GRUB_GFXMODE=1920x1080,auto. Sem o pacote, volta ao Breeze.

Visual
- Aparência controlada só pelas Configurações do KDE (sem o Alpendre Aparência).
- As frases do instalador citam a área de trabalho (Alpendre OS KDE Plasma), não a base; vale para todas as versões (Fernando, 23/12/2026).
- Global Themes completos Alpendre Claro e Alpendre Escuro, com transparência regulável (efeitos Transparência e Desfoque, painel translúcido).
- Janelas com cantos arredondados de 16 px, sem borda colorida (decidido em 09/12/2026) e sem sombra visível; botões redondos estilo macOS (Sierra Breeze Enhanced, com o mesmo raio).
- Janelas maximizadas e lado a lado com espaço em volta, estilo macOS (script do KWin alpendre-espaco-janelas); painel sempre flutuante. Chrome com a barra de título do sistema.
- Botão Iniciar com a porta do Alpendre.
- Ícones: elementary-xfce (base dos temas Alpendre), Breeze, Papirus, Kora e Colloid; todo tema de ícones busca no Breeze o que falta. Cursores: Bibata (padrão), Breeze e DMZ. Nada de temas de outros ambientes além desses.
- Papéis de parede do Alpendre Debian junto com os do KDE. App de boas-vindas no primeiro login.

Reaproveitar do Alpendre Debian antigo só o que for compatível com Ubuntu/KDE, e do Guia Ubuntu REDE.SP (artefato) o que não for específico do trabalho.
- Tela de inicialização (decidido em 20/12/2026, a partir do Zorin num Dell): tema alpendre-plymouth no módulo two-step, o mesmo do tema "bgrt": no centro o logo do fabricante que a placa-mãe guarda (tabela BGRT do UEFI), no mesmo lugar da BIOS e sem a tela piscar; sem ele (VM, PC montado), a porta do Alpendre; embaixo o nome Alpendre OS com o brilho. A Noto Sans vai no initramfs por um gancho do próprio pacote (sem fonte, nenhum texto aparecia).
- Menu do pendrive com o tema do GRUB do Alpendre (20/12/2026), que passou a ter o visual dos temas do Ventoy do Alpendre (sombra à esquerda, sem painel, seleção branca translúcida, ícones na cor da marca): o build copia o alpendre-grub-tema para /boot/grub/themes da ISO (o GRUB assinado já traz gfxterm, gfxmenu, PNG e JPEG).
- Verificação do pendrive (20/12/2026): a ISO traz o md5sum.txt e o casper-md5check confere os arquivos a cada boot ao vivo, com a barra de progresso na tela de inicialização (Ctrl+C pula). Os textos dessa tela são do casper e do Plymouth do Ubuntu, em inglês.
- Aviso de tirar o pendrive em português (20/12/2026): o casper-stop não tem tradução; o hook 0900-casper-portugues troca o texto ("Retire o pendrive e aperte Enter").
- ª e º no EUA internacional (23/12/2026, pedido do Fernando): Alt da direita + 9 e Alt da direita + 0, como no Mac, no lugar das aspas simples curvas. É o pacote alpendre-teclado, do alpendre-componentes, igual em todas as versões; ele refaz o ajuste a cada atualização do xkb-data.
