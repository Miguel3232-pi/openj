import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation

    function nextSlide() {
        presentation.goToNextSlide();
    }

    Timer {
        id: avancar
        interval: 9000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#2a1458"
            Text {
                anchors.centerIn: parent
                width: parent.width * 0.8
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 26
                text: "Bem-vindo ao OpenJ\n\nMenu Iniciar, barra de tarefas e explorador de arquivos no lugar que você espera."
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#3b1c7a"
            Text {
                anchors.centerIn: parent
                width: parent.width * 0.8
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 26
                text: "Navegador Chrome e programas .exe\n\nNa primeira vez que o computador ligar com internet, o OpenJ instala o Chrome e o suporte a .exe."
            }
        }
    }

    Slide {
        Rectangle {
            anchors.fill: parent
            color: "#4b1fa8"
            Text {
                anchors.centerIn: parent
                width: parent.width * 0.8
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: "white"
                font.pixelSize: 26
                text: "Quase pronto\n\nDepois da instalação, reinicie e tire o pendrive."
            }
        }
    }
}
