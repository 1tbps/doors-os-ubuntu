Doors OS - Base Ubuntu: distribuição Linux própria do Fernando, sucessora do Doors OS base Debian.

Regras de trabalho
- Responder sempre em português, uma resposta por vez.
- Testes em VM só depois de juntar um lote razoável de alterações.
- Toda correção feita aqui vale também para o doors-os-debian e o doors-os-pop (e vice-versa), no mesmo trabalho: o que for comum vai para o doors-componentes; o que for da distribuição, em todas, respeitando as diferenças de base (veja CLAUDE.md).

Base
- Acompanha as versões semestrais do Ubuntu (hoje 26.10). Só amd64, kernel padrão do Ubuntu, Secure Boot ligado.
- Versão: mesmo número do Ubuntu + codinome de tipos de porta em ordem alfabética (26.10 Arco, 27.04 Báscula...). A mesma lista do Doors base Debian, mas cada distribuição anda no seu ritmo (o codinome não precisa coincidir entre elas). Em desenvolvimento: "26.10 Arco dev N" (pacotes 26.10~devN). Depois do final: 26.10.1, 26.10.2...
- Repositórios: doors-os-ubuntu (código da distribuição), doors-componentes (peças comuns às versões do Doors: Digitação, etiquetas Linux e Windows, Corporativo, tema, papéis de parede, arte...) doors-os-apt (pacotes das duas distribuições, GitHub Pages: pool/comum para o que serve a todas, pool/<suíte> para o de cada uma) doors-os-debian e doors-os-pop (a versão COSMIC, base Pop!_OS 26.04, decidida em 13/12/2026). Só esses cinco: nada de repositórios antigos guardados apontando para outros. Os componentes chegam à ISO e às máquinas pelo APT; cada pacote tem versão própria, por data.
- Apagados: doors-os (Doors Debian antigo; histórico guardado num git bundle) e doors-os-ubuntu-apt. O doors-os-apt é recriado vazio com o mesmo nome (o antigo era do Debian, com outra chave). O Doors Debian será recriado do zero no doors-os-debian, usando os mesmos componentes.
- Só do Ubuntu 26.04 em diante; nada de compatibilidade com versões antigas.
- Doors Digitação em Python + Qt 6 para todas as versões (a versão Rust/GTK4 fica só no histórico).

Sistema
- KDE Plasma puro, sem apps de outros ambientes; apps GTK do Doors convertidos para Qt/kdialog.
- Wayland padrão; sessão X11 instalada enquanto o KDE oferecer (a 26.10 é a última com X11).
- Acesso remoto: xrdp na sessão X11 (aceita usuários do domínio) e RustDesk/AnyDesk para acesso sem ninguém; o KRDP vem instalado e substitui o xrdp quando a base tiver Plasma 6.9 + Plasma Login Manager com login remoto (bugs KDE 481912 e 527191).
- BTRFS (@ e @home) com Timeshift; snapshot automático antes de atualizações apt; frequência definida pelo usuário.
- Sem Snap. Flatpak + Flathub de fábrica. Navegadores em .deb: Google Chrome (padrão, repositório do Google) e Firefox (repositório oficial da Mozilla). Flatpak não por causa do token do certificado. Editor só o Sublime Text.
- Atualizações e troca de versão só pelo Discover.
- Teclados ABNT2 e EUA internacional com teclas mortas. zram, impressoras e Bluetooth ativos.

Instalador (Calamares)
- Sessão ao vivo (pendrive): usuário doorsos, senha temporária doorsos e nome "Doors OS", iguais nas três distribuições (decidido em 18/12/2026; usuário em /etc/casper.conf, senha pelo doors-senha-ao-vivo.service, que roda só no pendrive). Antes: usuário doors (casper; o casper deixava a senha vazia).
- Grupos opcionais: NVIDIA proprietário, codecs, fontes Microsoft, Corporativo (domínio, pasta do scanner, VPN SSTP, SSH), Thincast (Área de Trabalho Remota pelo Flathub, desde 17/12/2026; o Remmina vem de fábrica, com os plugins, desde 18/12/2026) e os itens do Guia Ubuntu REDE.SP.
- Entrada de boot na placa-mãe: "Doors OS (Debian)" e "Doors OS (Ubuntu)" (decidido em 12/12/2026), gravada pelo /usr/lib/doors/efi-nome depois do GRUB; o mesmo nome no BOOTX64.CSV do shim, regravado depois de cada apt. Pela variante e não pela versão, porque a entrada é gravada uma vez só e a versão muda nas atualizações. As atualizações do GRUB não mexem mais na placa-mãe (grub2/update_nvram false). A entrada "Doors OS", que o grub-install do Ubuntu 26.10 e do Debian grava com o nome do sistema, é apagada junto (23/12/2026): sem isso o Doors aparecia duas vezes.
- Menu do GRUB só com dual boot (decidido em 18/12/2026, como no Doors Pop, onde o menu fica escondido): o /etc/default/grub.d/99-doors-tema.cfg roda o os-prober a cada update-grub; com outro sistema no computador, menu visível por 5 segundos; só com o Doors, escondido (GRUB_TIMEOUT_STYLE=hidden, GRUB_TIMEOUT=0; abre segurando Shift ou Esc).
- Menu do GRUB com o tema do Doors (pacote doors-grub-tema, do doors-componentes; decidido em 12/12/2026): fundo Túnel subterrâneo antigo, menu à esquerda num painel escuro com desfoque, seleção em âmbar, textos em português e ícones por sistema (distro-grub-themes, GPL-3.0). GRUB_GFXMODE=1920x1080,auto. Sem o pacote, volta ao Breeze.

Visual
- Aparência controlada só pelas Configurações do KDE (sem o Doors Aparência).
- As frases do instalador citam a área de trabalho (Doors OS KDE Plasma), não a base; vale para todas as versões (Fernando, 23/12/2026).
- Global Themes completos Doors Claro e Doors Escuro, com transparência regulável (efeitos Transparência e Desfoque, painel translúcido).
- Janelas com cantos arredondados de 16 px, sem borda colorida (decidido em 09/12/2026) e sem sombra visível; botões redondos estilo macOS (Sierra Breeze Enhanced, com o mesmo raio).
- Janelas maximizadas e lado a lado com espaço em volta, estilo macOS (script do KWin doors-espaco-janelas); painel sempre flutuante. Chrome com a barra de título do sistema.
- Botão Iniciar com a porta do Doors.
- Ícones: elementary-xfce (base dos temas Doors), Breeze, Papirus, Kora e Colloid; todo tema de ícones busca no Breeze o que falta. Cursores: Bibata (padrão), Breeze e DMZ. Nada de temas de outros ambientes além desses.
- Papéis de parede do Doors Debian junto com os do KDE. App de boas-vindas no primeiro login.

Reaproveitar do Doors Debian antigo só o que for compatível com Ubuntu/KDE, e do Guia Ubuntu REDE.SP (artefato) o que não for específico do trabalho.
- Tela de inicialização (decidido em 20/12/2026, a partir do Zorin num Dell): tema doors-plymouth no módulo two-step, o mesmo do tema "bgrt": no centro o logo do fabricante que a placa-mãe guarda (tabela BGRT do UEFI), no mesmo lugar da BIOS e sem a tela piscar; sem ele (VM, PC montado), a porta do Doors; embaixo o nome Doors OS com o brilho. A Noto Sans vai no initramfs por um gancho do próprio pacote (sem fonte, nenhum texto aparecia).
- Menu do pendrive com o tema do GRUB do Doors (20/12/2026), que passou a ter o visual dos temas do Ventoy do Doors (sombra à esquerda, sem painel, seleção branca translúcida, ícones na cor da marca): o build copia o doors-grub-tema para /boot/grub/themes da ISO (o GRUB assinado já traz gfxterm, gfxmenu, PNG e JPEG).
- Verificação do pendrive (20/12/2026): a ISO traz o md5sum.txt e o casper-md5check confere os arquivos a cada boot ao vivo, com a barra de progresso na tela de inicialização (Ctrl+C pula). Os textos dessa tela são do casper e do Plymouth do Ubuntu, em inglês.
- Aviso de tirar o pendrive em português (20/12/2026): o casper-stop não tem tradução; o hook 0900-casper-portugues troca o texto ("Retire o pendrive e aperte Enter").
- ª e º no EUA internacional (23/12/2026, pedido do Fernando): Alt da direita + 9 e Alt da direita + 0, como no Mac, no lugar das aspas simples curvas. É o pacote doors-teclado, do doors-componentes, igual em todas as versões; ele refaz o ajuste a cada atualização do xkb-data.
