import QtQuick
import QtQuick.Controls

TextField {
    id: root
    implicitHeight: 36
    leftPadding: 12
    rightPadding: 12
    font.pixelSize: 13
    color: Theme.text
    placeholderTextColor: Theme.subtext
    selectionColor: Theme.accent
    selectedTextColor: "white"
    verticalAlignment: TextInput.AlignVCenter

    background: Rectangle {
        radius: Theme.smallRadius
        color: Theme.surface2
        border.width: root.activeFocus ? 2 : 1
        border.color: root.activeFocus ? Theme.accent : Theme.border
    }
}
