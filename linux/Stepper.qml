import QtQuick

// [-] value [+] control
Rectangle {
    id: root
    property int value: 0
    property int from: 0
    property int to: 10
    signal valueModified(int value)

    property int _v: 0
    onValueChanged: _v = value
    Component.onCompleted: _v = value

    function set(v) {
        v = Math.max(from, Math.min(to, v))
        if (v !== _v) { _v = v; valueModified(v) }
    }

    implicitWidth: 112
    implicitHeight: 34
    radius: Theme.smallRadius
    color: Theme.surface2

    Row {
        anchors.fill: parent
        Repeater {
            model: 3
            delegate: Item {
                id: cell
                required property int index
                width: index === 1 ? root.width - 2 * 36 : 36
                height: root.height

                Text {
                    anchors.centerIn: parent
                    text: cell.index === 0 ? "−" : cell.index === 2 ? "+" : ("" + root._v)
                    color: cell.index === 1 ? Theme.text
                         : ((cell.index === 0 && root._v <= root.from) || (cell.index === 2 && root._v >= root.to)) ? Theme.subtext
                         : Theme.accent
                    font.pixelSize: cell.index === 1 ? 14 : 18
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: cell.index !== 1
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.set(root._v + (cell.index === 0 ? -1 : 1))
                }
            }
        }
    }
}
