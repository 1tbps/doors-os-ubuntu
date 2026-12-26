// Alpendre OS: apresentação durante a instalação. Mostra os papéis de parede do Alpendre em ordem
// sorteada, com uma frase sobre o sistema embaixo.
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation
    function onActivate() { tempo.running = true }
    function onLeave() { tempo.running = false }

    property var papeis: [
        "AlpendreAurora", "AlpendreBibliotecadia", "AlpendreBibliotecanoite", "AlpendreCidadefuturista", "AlpendreCidadegotica",
        "AlpendreColina", "AlpendreDunas", "AlpendreGoticadia", "AlpendreGreenline", "AlpendreIlhaflutuante",
        "AlpendreOceano", "AlpendreOrla", "AlpendrePortaencantada", "AlpendrePortalbosque", "AlpendrePortalinferno",
        "AlpendrePortalmontanhas", "AlpendreTeias", "AlpendreTrilhos", "AlpendreTunel"
    ]
    property var frases: [
        "Bem-vindo ao Alpendre OS KDE Plasma.",
        "Atualizações e novas versões chegam pela Central de Programas (Discover).",
        "O Timeshift guarda cópias do sistema para voltar atrás se algo der errado.",
        "Chrome, Firefox, Sublime Text e VLC já vêm instalados.",
        "Mais programas no Discover, inclusive do Flathub.",
        "Aparência, papel de parede e temas: tudo nas Configurações do sistema."
    ]
    property int atual: 0

    function embaralhar(lista) {
        var a = lista.slice()
        for (var i = a.length - 1; i > 0; i--) {
            var j = Math.floor(Math.random() * (i + 1))
            var t = a[i]; a[i] = a[j]; a[j] = t
        }
        return a
    }
    Component.onCompleted: papeis = embaralhar(papeis)

    Timer {
        id: tempo
        interval: 7000; running: true; repeat: true
        onTriggered: presentation.atual = (presentation.atual + 1) % presentation.papeis.length
    }

    Slide {
        Image {
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 1920   // as imagens têm 5120x2880: não ocupar a memória à toa
            source: "file:///usr/share/wallpapers/" + presentation.papeis[presentation.atual] + "/contents/images/5120x2880.jpg"
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: frase.implicitHeight + 24
            color: "#99000000"
            Text {
                id: frase
                anchors.centerIn: parent
                width: parent.width - 40
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 16
                text: presentation.frases[presentation.atual % presentation.frases.length]
            }
        }
    }
}
