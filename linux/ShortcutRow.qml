import QtQuick

// Shows a librepods-ctl command with a button copying it to the clipboard.
SettingRow {
    id: root
    property string command: ""

    subtitle: "librepods-ctl " + command

    // Invisible helper: TextEdit is the simplest way to reach the clipboard from QML
    TextEdit {
        id: clipboard
        visible: false
        width: 0
        height: 0
        function copyText(t) {
            text = t
            selectAll()
            copy()
            deselect()
        }
    }

    PillButton {
        id: copyBtn
        primary: false
        property bool copied: false
        text: copied ? qsTr("Copied") : qsTr("Copy")
        onClicked: {
            clipboard.copyText(root.subtitle)
            copied = true
            resetTimer.restart()
        }
        Timer {
            id: resetTimer
            interval: 1500
            onTriggered: copyBtn.copied = false
        }
    }
}
