import QtQuick
import QtQuick.Layouts

// One battery gauge with its percentage and label.
ColumnLayout {
    id: root
    property bool inEar: true
    property string iconSource
    property int batteryLevel: 0
    property bool isCharging: false
    property string indicator: ""   // "L", "R" or ""
    property string label: ""
    property real ringSize: 96

    spacing: 6
    opacity: inEar ? 1 : 0.5
    Behavior on opacity { NumberAnimation { duration: 250 } }

    BatteryRing {
        Layout.alignment: Qt.AlignHCenter
        ringSize: root.ringSize
        imageScale: root.indicator === "" ? 0.62 : 0.56
        level: root.batteryLevel
        charging: root.isCharging
        imageSource: root.iconSource
        mirror: root.indicator === "R"
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.batteryLevel + "%"
        color: Theme.text
        font.pixelSize: 17
        font.weight: Font.Bold
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.label
        color: Theme.subtext
        font.pixelSize: 12
    }
}
