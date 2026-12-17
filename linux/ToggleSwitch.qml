import QtQuick

// iOS-like switch. Emits toggled() only on user interaction.
Item {
    id: root
    property bool checked: false
    signal toggled(bool checked)

    function flip() {
        checked = !checked
        toggled(checked)
    }

    implicitWidth: 46
    implicitHeight: 28
    activeFocusOnTab: true
    Keys.onSpacePressed: flip()

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.trackOff
        border.width: root.activeFocus ? 2 : 0
        border.color: Qt.lighter(Theme.accent, 1.3)
        Behavior on color { ColorAnimation { duration: 160 } }

        Rectangle {
            width: parent.height - 6
            height: width
            radius: width / 2
            y: 3
            x: root.checked ? parent.width - width - 3 : 3
            color: "white"
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.06)
            Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.flip()
    }
}
