import QtQuick

// Round button showing an SF Symbols glyph.
Rectangle {
    id: root
    property string glyph: ""
    signal clicked()

    implicitWidth: 40
    implicitHeight: 40
    radius: width / 2
    color: ma.pressed ? Theme.surfaceHover : ma.containsMouse ? Theme.surface2 : Theme.surface
    border.width: 1
    border.color: Theme.border
    Behavior on color { ColorAnimation { duration: 120 } }

    FontLoader {
        id: sfSymbols
        source: "qrc:/icons/assets/fonts/SF-Symbols-6.ttf"
    }

    Text {
        anchors.centerIn: parent
        font.family: sfSymbols.name
        font.pixelSize: 17
        text: root.glyph
        color: Theme.text
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
