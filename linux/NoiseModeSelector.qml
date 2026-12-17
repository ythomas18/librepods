import QtQuick
import QtQuick.Layouts

// Four tiles to pick the noise control mode.
Item {
    id: root
    property int currentIndex: 0
    property var labels: ["Off", "Noise Cancellation", "Transparency", "Adaptive"]
    signal activated(int index)

    property int _sel: 0
    onCurrentIndexChanged: _sel = currentIndex
    Component.onCompleted: _sel = currentIndex

    Layout.fillWidth: true
    implicitHeight: 96

    RowLayout {
        anchors.fill: parent
        spacing: 8

        Repeater {
            model: 4
            delegate: Rectangle {
                id: tile
                required property int index
                readonly property bool selected: root._sel === index

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                radius: 14
                color: selected ? Theme.accent : (ma.containsMouse ? Theme.surfaceHover : Theme.surface2)
                Behavior on color { ColorAnimation { duration: 180 } }
                scale: ma.pressed ? 0.95 : 1
                Behavior on scale { NumberAnimation { duration: 110 } }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    spacing: 8

                    ModeIcon {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        mode: tile.index
                        color: tile.selected ? "white" : Theme.text
                    }
                    Text {
                        Layout.fillWidth: true
                        text: root.labels[tile.index]
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.pixelSize: 11
                        font.weight: tile.selected ? Font.DemiBold : Font.Medium
                        color: tile.selected ? "white" : Theme.subtext
                    }
                }

                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root._sel !== tile.index) {
                            root._sel = tile.index
                            root.activated(tile.index)
                        }
                    }
                }
            }
        }
    }
}
