import QtQuick 2.0
import calamares.slideshow 1.0

Presentation {
    id: presentation

    // Sin esto el fondo es blanco y los textos claros no se leen
    Rectangle {
        anchors.fill: parent
        color: "#1b1e23"
    }

    Timer {
        interval: 9000
        running: true
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    component Diapositiva: Slide {
        property string titulo
        property string detalle
        Column {
            anchors.centerIn: parent
            width: parent.width * 0.8
            spacing: 18
            Text {
                width: parent.width
                text: titulo
                font.pixelSize: 28
                font.bold: true
                color: "#74b9f2"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                text: detalle
                font.pixelSize: 17
                color: "#e6e9ed"
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }
    }

    Diapositiva {
        titulo: "Todo a mano"
        detalle: "Tus programas de siempre están en la barra de abajo. El resto, en Programas, arriba a la izquierda."
    }
    Diapositiva {
        titulo: "Listo para usar"
        detalle: "Navegador, documentos, planillas, fotos, videos e impresoras ya vienen incluidos."
    }
    Diapositiva {
        titulo: "Más programas"
        detalle: "Abrí la Tienda (el ícono de la bolsa) para buscar e instalar otros."
    }
}
