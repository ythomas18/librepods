import QtQuick

// Vector icons for the noise control modes.
// 0 = Off, 1 = Noise Cancellation, 2 = Transparency, 3 = Adaptive
Canvas {
    id: c
    property int mode: 0
    property color color: "white"

    implicitWidth: 28
    implicitHeight: 28
    antialiasing: true

    onModeChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var s = Math.min(width, height)
        var cx = width / 2, cy = height / 2
        var R = s * 0.42, r = s * 0.2
        var col = c.color.toString()
        ctx.strokeStyle = col
        ctx.fillStyle = col
        ctx.lineWidth = Math.max(1.6, s / 14)
        ctx.lineCap = "round"

        if (mode === 0) {
            ctx.beginPath(); ctx.arc(cx, cy, R * 0.9, 0, 2 * Math.PI); ctx.stroke()
            ctx.beginPath(); ctx.moveTo(cx - R * 0.62, cy + R * 0.62); ctx.lineTo(cx + R * 0.62, cy - R * 0.62); ctx.stroke()
        } else if (mode === 1) {
            ctx.beginPath(); ctx.arc(cx, cy, R, 0, 2 * Math.PI); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, r * 1.15, 0, 2 * Math.PI); ctx.fill()
        } else if (mode === 2) {
            ctx.beginPath(); ctx.arc(cx, cy, r, 0, 2 * Math.PI); ctx.stroke()
            var n = 12
            for (var i = 0; i < n; ++i) {
                var a = i * 2 * Math.PI / n
                ctx.beginPath()
                ctx.arc(cx + Math.cos(a) * R, cy + Math.sin(a) * R, ctx.lineWidth * 0.55, 0, 2 * Math.PI)
                ctx.fill()
            }
        } else {
            ctx.beginPath(); ctx.arc(cx, cy, R, 0, 2 * Math.PI); ctx.stroke()
            ctx.beginPath(); ctx.arc(cx, cy, r * 1.15, 0, 2 * Math.PI); ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(cx, cy)
            ctx.arc(cx, cy, r * 1.15, Math.PI / 2, 3 * Math.PI / 2)
            ctx.closePath()
            ctx.fill()
        }
    }
}
