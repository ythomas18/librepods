import QtQuick

// Segmented control with a sliding highlight.
// `currentIndex` follows the backend; `activated(index)` fires on user choice.
Rectangle {
    id: root
    property var model: []
    property int currentIndex: 0
    signal activated(int index)

    property int _sel: 0
    onCurrentIndexChanged: _sel = currentIndex
    Component.onCompleted: _sel = currentIndex

    readonly property real segW: (width - 6) / Math.max(1, model.length)

    implicitWidth: 300
    implicitHeight: 36
    radius: Theme.smallRadius
    color: Theme.surface2
    activeFocusOnTab: true

    function choose(i) {
        if (i < 0 || i >= model.length || i === _sel) return
        _sel = i
        activated(i)
    }
    Keys.onLeftPressed: choose(_sel - 1)
    Keys.onRightPressed: choose(_sel + 1)

    Rectangle {
        y: 3
        x: 3 + root._sel * root.segW
        width: root.segW
        height: root.height - 6
        radius: Theme.smallRadius - 2
        color: Theme.segmentSel
        border.width: 1
        border.color: root.activeFocus ? Theme.accent : Theme.border
        Behavior on x { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    }

    Row {
        x: 3
        y: 3
        height: root.height - 6

        Repeater {
            model: root.model
            delegate: Item {
                id: seg
                required property int index
                required property var modelData
                width: root.segW
                height: parent.height

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    text: seg.modelData
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 13
                    font.weight: root._sel === seg.index ? Font.DemiBold : Font.Normal
                    color: root._sel === seg.index ? Theme.text : Theme.subtext
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.choose(seg.index)
                }
            }
        }
    }
}
