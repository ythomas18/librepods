import QtQuick
import QtQuick.Layouts

// Rounded surface that stacks its children vertically.
Rectangle {
    id: root
    default property alias content: col.data
    property int padding: 16
    property alias spacing: col.spacing

    Layout.fillWidth: true
    implicitHeight: col.implicitHeight + padding * 2
    radius: Theme.radius
    color: Theme.surface
    border.width: 1
    border.color: Theme.border

    Behavior on color { ColorAnimation { duration: 200 } }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.padding
        spacing: 0
    }
}
