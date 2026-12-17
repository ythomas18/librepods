import QtQuick

// SettingRow with a switch; the whole row is clickable.
// `value` follows the backend, the switch updates optimistically on click.
SettingRow {
    id: root
    property bool value: false
    signal toggled(bool checked)

    clickable: true
    onClicked: sw.flip()
    onValueChanged: sw.checked = value
    Component.onCompleted: sw.checked = value

    ToggleSwitch {
        id: sw
        onToggled: (c) => root.toggled(c)
    }
}
