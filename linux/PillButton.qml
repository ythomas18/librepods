import QtQuick

Rectangle {
    id: root
    property string text: ""
    property bool primary: true
    signal clicked()

    implicitWidth: label.implicitWidth + 28
    implicitHeight: 36
    radius: Theme.smallRadius
    opacity: enabled ? 1 : 0.45
    color: primary
           ? (ma.pressed ? Qt.darker(Theme.accent, 1.15) : ma.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent)
           : (ma.pressed || ma.containsMouse ? Theme.surfaceHover : Theme.surface2)
    Behavior on color { ColorAnimation { duration: 120 } }
    scale: ma.pressed ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: 100 } }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.primary ? "white" : Theme.text
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
