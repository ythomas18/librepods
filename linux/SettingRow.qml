import QtQuick
import QtQuick.Layouts

// A list row: title + optional subtitle on the left, any control on the right.
Item {
    id: root
    property string title: ""
    property string subtitle: ""
    property bool clickable: false
    property int inset: 12
    default property alias trailing: trailingBox.data
    signal clicked()

    Layout.fillWidth: true
    implicitHeight: Math.max(54, textCol.implicitHeight + 22, trailingBox.implicitHeight + 16)

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: Theme.smallRadius + 2
        color: Theme.surface2
        opacity: root.clickable && hover.containsMouse ? 0.6 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: root.clickable
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }

    ColumnLayout {
        id: textCol
        anchors.left: parent.left
        anchors.leftMargin: root.inset
        anchors.right: trailingBox.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Text {
            Layout.fillWidth: true
            text: root.title
            color: Theme.text
            font.pixelSize: 14
            font.weight: Font.Medium
            wrapMode: Text.WordWrap
        }
        Text {
            Layout.fillWidth: true
            visible: root.subtitle !== ""
            text: root.subtitle
            color: Theme.subtext
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    Row {
        id: trailingBox
        anchors.right: parent.right
        anchors.rightMargin: root.inset
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
    }
}
