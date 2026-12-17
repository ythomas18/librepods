import QtQuick

// Device image surrounded by a circular battery gauge.
Item {
    id: root
    property int level: 0
    property bool charging: false
    property string imageSource: ""
    property bool mirror: false
    property real ringSize: 100
    property real imageScale: 0.56

    readonly property color levelColor: charging ? Theme.green
                                       : level <= 20 ? Theme.red
                                       : level <= 40 ? Theme.orange
                                       : Theme.green

    implicitWidth: ringSize
    implicitHeight: ringSize

    Canvas {
        id: ring
        anchors.fill: parent
        antialiasing: true
        property real progress: Math.max(0, Math.min(1, root.level / 100))
        property color fg: root.levelColor
        property color bg: Theme.track
        Behavior on progress { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
        onProgressChanged: requestPaint()
        onFgChanged: requestPaint()
        onBgChanged: requestPaint()
        onWidthChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var lw = 6
            var r = Math.min(width, height) / 2 - lw / 2 - 1
            var cx = width / 2, cy = height / 2
            ctx.lineWidth = lw
            ctx.lineCap = "round"
            ctx.strokeStyle = bg.toString()
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, 2 * Math.PI); ctx.stroke()
            if (progress > 0) {
                ctx.strokeStyle = fg.toString()
                ctx.beginPath()
                ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * progress)
                ctx.stroke()
            }
        }
    }

    Image {
        anchors.centerIn: parent
        width: root.ringSize * root.imageScale
        height: width
        source: root.imageSource
        fillMode: Image.PreserveAspectFit
        mipmap: true
        smooth: true
        mirror: root.mirror
    }

    // Charging badge
    Rectangle {
        visible: root.charging
        width: 26
        height: 26
        radius: 13
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        color: Theme.green
        border.width: 3
        border.color: Theme.surface

        Canvas {
            anchors.centerIn: parent
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = "#FFFFFF"
                ctx.beginPath()
                ctx.moveTo(7.5, 0)
                ctx.lineTo(1, 8)
                ctx.lineTo(5.5, 8)
                ctx.lineTo(4.5, 14)
                ctx.lineTo(11, 5.5)
                ctx.lineTo(6.5, 5.5)
                ctx.closePath()
                ctx.fill()
            }
        }

        SequentialAnimation on opacity {
            running: root.charging
            loops: Animation.Infinite
            NumberAnimation { to: 0.65; duration: 1400; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
        }
    }
}
