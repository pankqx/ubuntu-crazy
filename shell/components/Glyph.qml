import QtQuick
import qs.config

// Roamsa's own icon set, drawn from circles, squares and triangles on a
// 24×24 grid. No icon font, no borrowed artwork: every glyph is geometry.
Canvas {
    id: root

    property string name: "circle"
    property color color: Theme.ink
    property color accent: Theme.red
    property real size: 22
    property real weight: Theme.cyber ? 1.8 : 2.4

    implicitWidth: size
    implicitHeight: size
    renderStrategy: Canvas.Cooperative
    antialiasing: true

    onNameChanged: requestPaint()
    onColorChanged: requestPaint()
    onAccentChanged: requestPaint()
    onWeightChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        const k = Math.min(width, height) / 24
        ctx.scale(k, k)
        ctx.lineWidth = root.weight
        ctx.lineCap = Theme.cyber ? "butt" : "square"
        ctx.lineJoin = "miter"
        ctx.strokeStyle = root.color
        ctx.fillStyle = root.color
        const fn = icons[root.name] || icons["circle"]
        fn(ctx, root.color, root.accent)
    }

    // helpers -----------------------------------------------------------------
    function ring(c, x, y, r) { c.beginPath(); c.arc(x, y, r, 0, Math.PI * 2); c.stroke() }
    function dot(c, x, y, r) { c.beginPath(); c.arc(x, y, r, 0, Math.PI * 2); c.fill() }
    function line(c, pts) { c.beginPath(); c.moveTo(pts[0], pts[1]); for (let i = 2; i < pts.length; i += 2) c.lineTo(pts[i], pts[i + 1]); c.stroke() }
    function poly(c, pts) { c.beginPath(); c.moveTo(pts[0], pts[1]); for (let i = 2; i < pts.length; i += 2) c.lineTo(pts[i], pts[i + 1]); c.closePath(); c.fill() }
    function arc(c, x, y, r, a0, a1) { c.beginPath(); c.arc(x, y, r, a0, a1); c.stroke() }

    readonly property var icons: ({
        "circle":   (c) => dot(c, 12, 12, 8),
        "apps":     (c, ink, acc) => { c.fillRect(3, 3, 8, 8); dot(c, 17, 7, 4); poly(c, [7, 13, 11, 21, 3, 21]); c.fillStyle = acc; c.fillRect(13, 13, 8, 8) },
        "search":   (c) => { ring(c, 10, 10, 6); line(c, [15, 15, 21, 21]) },
        "wifi":     (c) => { arc(c, 12, 19, 14, -2.36, -0.78); arc(c, 12, 19, 9, -2.36, -0.78); arc(c, 12, 19, 4, -2.36, -0.78); dot(c, 12, 19, 1.8) },
        "wifi-off": (c, ink, acc) => { arc(c, 12, 19, 14, -2.36, -0.78); arc(c, 12, 19, 9, -2.36, -0.78); c.strokeStyle = acc; line(c, [4, 4, 20, 20]) },
        "ethernet": (c) => { c.strokeRect(5, 4, 14, 10); line(c, [12, 14, 12, 20]); line(c, [6, 20, 18, 20]) },
        "volume":   (c) => { poly(c, [3, 9, 8, 9, 13, 4, 13, 20, 8, 15, 3, 15]); arc(c, 13, 12, 4, -0.9, 0.9); arc(c, 13, 12, 8, -0.9, 0.9) },
        "mute":     (c, ink, acc) => { poly(c, [3, 9, 8, 9, 13, 4, 13, 20, 8, 15, 3, 15]); c.strokeStyle = acc; line(c, [16, 9, 22, 15]); line(c, [22, 9, 16, 15]) },
        "mic":      (c) => { c.fillRect(9, 3, 6, 11); arc(c, 12, 11, 6, 0, Math.PI); line(c, [12, 17, 12, 21]) },
        "bluetooth":(c) => { line(c, [6, 7, 17, 16, 12, 20, 12, 4, 17, 8, 6, 17]) },
        "bell":     (c) => { c.beginPath(); c.moveTo(5, 17); c.lineTo(5, 11); c.arc(12, 11, 7, Math.PI, 0); c.lineTo(19, 17); c.closePath(); c.fill(); dot(c, 12, 20, 2) },
        "bell-off": (c, ink, acc) => { c.beginPath(); c.moveTo(5, 17); c.lineTo(5, 11); c.arc(12, 11, 7, Math.PI, 0); c.lineTo(19, 17); c.closePath(); c.stroke(); c.strokeStyle = acc; line(c, [3, 3, 21, 21]) },
        "moon":     (c) => { c.beginPath(); c.arc(12, 12, 8, 0, Math.PI * 2); c.fill(); c.globalCompositeOperation = "destination-out"; dot(c, 16, 9, 7); c.globalCompositeOperation = "source-over" },
        "sun":      (c) => { dot(c, 12, 12, 4.5); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4; line(c, [12 + Math.cos(a) * 7.5, 12 + Math.sin(a) * 7.5, 12 + Math.cos(a) * 10, 12 + Math.sin(a) * 10]) } },
        "power":    (c) => { arc(c, 12, 13, 8, -1.1, 4.25); line(c, [12, 3, 12, 11]) },
        "lock":     (c) => { c.fillRect(5, 11, 14, 10); arc(c, 12, 10, 4.5, Math.PI, 0); line(c, [7.5, 10, 7.5, 11]); line(c, [16.5, 10, 16.5, 11]) },
        "logout":   (c) => { line(c, [10, 4, 4, 4, 4, 20, 10, 20]); line(c, [10, 12, 21, 12]); poly(c, [16, 7, 22, 12, 16, 17]) },
        "restart":  (c) => { arc(c, 12, 12, 7.5, -2.6, 2.4); poly(c, [3, 4, 9, 4, 4.5, 10]) },
        "sleep":    (c) => { line(c, [4, 5, 11, 5, 4, 13, 11, 13]); line(c, [13, 12, 20, 12, 13, 20, 20, 20]) },
        "settings": (c, ink, acc) => { ring(c, 12, 12, 7); for (let i = 0; i < 6; i++) { const a = i * Math.PI / 3; c.save(); c.translate(12 + Math.cos(a) * 9, 12 + Math.sin(a) * 9); c.rotate(a); c.fillRect(-1.6, -1.6, 3.2, 3.2); c.restore() } c.fillStyle = acc; dot(c, 12, 12, 2.6) },
        "palette":  (c, ink, acc) => { ring(c, 12, 12, 9); dot(c, 8, 9, 2); dot(c, 13, 7, 2); dot(c, 16.5, 11, 2); c.fillStyle = acc; dot(c, 10, 15.5, 2.4) },
        "pulse":    (c, ink, acc) => { line(c, [2, 13, 7, 13, 9.5, 6, 14, 19, 16.5, 11, 22, 11]); c.fillStyle = acc; dot(c, 22, 11, 2) },
        "cpu":      (c) => { c.strokeRect(6, 6, 12, 12); c.fillRect(9.5, 9.5, 5, 5); for (let i = 0; i < 3; i++) { const p = 8 + i * 4; line(c, [p, 2, p, 5]); line(c, [p, 19, p, 22]); line(c, [2, p, 5, p]); line(c, [19, p, 22, p]) } },
        "gpu":      (c, ink, acc) => { c.strokeRect(2, 6, 20, 12); ring(c, 9, 12, 3.4); c.fillStyle = acc; c.fillRect(15, 9, 4, 6) },
        "ram":      (c) => { c.strokeRect(2, 7, 20, 9); for (let i = 0; i < 4; i++) c.fillRect(5 + i * 4.2, 9.5, 2.6, 4); line(c, [5, 16, 5, 19]); line(c, [19, 16, 19, 19]) },
        "disk":     (c, ink, acc) => { ring(c, 12, 12, 9); c.fillStyle = acc; dot(c, 12, 12, 3) },
        "net":      (c, ink, acc) => { poly(c, [7, 3, 12, 9, 2, 9]); c.fillRect(5.5, 9, 3, 11); c.fillStyle = acc; poly(c, [17, 21, 22, 15, 12, 15]); c.fillRect(15.5, 4, 3, 11) },
        "thermo":   (c, ink, acc) => { c.strokeRect(9.5, 3, 5, 12); c.fillStyle = acc; dot(c, 12, 18, 4); c.fillRect(11, 8, 2, 8) },
        "battery":  (c) => { c.strokeRect(2.5, 7, 17, 10); c.fillRect(20, 10, 2.5, 4) },
        "bolt":     (c) => { poly(c, [13, 2, 5, 14, 11, 14, 9, 22, 19, 9, 13, 9]) },
        "play":     (c) => { poly(c, [7, 4, 20, 12, 7, 20]) },
        "pause":    (c) => { c.fillRect(6, 4, 4.5, 16); c.fillRect(13.5, 4, 4.5, 16) },
        "next":     (c) => { poly(c, [4, 5, 14, 12, 4, 19]); c.fillRect(15.5, 5, 3.5, 14) },
        "prev":     (c) => { poly(c, [20, 5, 10, 12, 20, 19]); c.fillRect(5, 5, 3.5, 14) },
        "close":    (c) => { line(c, [5, 5, 19, 19]); line(c, [19, 5, 5, 19]) },
        "plus":     (c) => { line(c, [12, 4, 12, 20]); line(c, [4, 12, 20, 12]) },
        "minus":    (c) => { line(c, [4, 12, 20, 12]) },
        "check":    (c) => { line(c, [4, 12, 10, 18, 20, 6]) },
        "sparkle":  (c, ink, acc) => { poly(c, [12, 2, 14, 10, 22, 12, 14, 14, 12, 22, 10, 14, 2, 12, 10, 10]); c.fillStyle = acc; dot(c, 19.5, 4.5, 2) },
        "shuffle":  (c, ink, acc) => { c.fillRect(3, 3, 8, 8); dot(c, 17, 17, 4); c.fillStyle = acc; poly(c, [17, 3, 21, 10, 13, 10]); line(c, [3, 21, 9, 15]) },
        "kill":     (c, ink, acc) => { c.strokeStyle = acc; ring(c, 12, 12, 9); line(c, [6, 18, 18, 6]) },
        "folder":   (c) => { poly(c, [2, 5, 9, 5, 11, 8, 22, 8, 22, 20, 2, 20]) },
        "terminal": (c) => { c.strokeRect(2.5, 4, 19, 16); line(c, [6, 9, 9.5, 12, 6, 15]); line(c, [12, 15, 17, 15]) },
        "info":     (c) => { ring(c, 12, 12, 9); c.fillRect(10.7, 10, 2.6, 7); dot(c, 12, 7, 1.6) },
        "eye":      (c) => { c.beginPath(); c.moveTo(2, 12); c.quadraticCurveTo(12, 2, 22, 12); c.quadraticCurveTo(12, 22, 2, 12); c.stroke(); dot(c, 12, 12, 3.2) },
        "sort":     (c) => { poly(c, [7, 3, 12, 10, 2, 10]); poly(c, [17, 21, 22, 14, 12, 14]) },
        "camera":   (c) => { c.strokeRect(2.5, 7, 19, 13); c.fillRect(8, 4, 8, 3); ring(c, 12, 13.5, 3.6) },
        "notes":    (c, ink, acc) => { c.strokeRect(4, 3, 16, 18); line(c, [8, 9, 16, 9]); line(c, [8, 13, 16, 13]); c.fillStyle = acc; c.fillRect(8, 16, 5, 2.4) },
        "shapes":   (c, ink, acc) => { dot(c, 8, 8, 5); c.fillStyle = acc; c.fillRect(12, 12, 9, 9); c.fillStyle = ink; poly(c, [5, 21, 9, 14, 13, 21]) },
        // ── files ─────────────────────────────────────────────────────────
        "home":     (c, ink, acc) => { line(c, [3, 11, 12, 3, 21, 11]); line(c, [5.5, 9.5, 5.5, 21, 18.5, 21, 18.5, 9.5]); c.fillStyle = acc; c.fillRect(10, 14, 4, 7) },
        "desktop":  (c, ink, acc) => { c.strokeRect(2.5, 4, 19, 12); line(c, [8, 21, 16, 21]); line(c, [12, 16, 12, 21]); c.fillStyle = acc; c.fillRect(5.5, 7, 4, 3) },
        "download": (c, ink, acc) => { line(c, [12, 3, 12, 15]); line(c, [6.5, 10, 12, 15.5, 17.5, 10]); c.fillStyle = acc; c.fillRect(4, 18.5, 16, 2.6) },
        "trash":    (c, ink, acc) => { line(c, [3, 6, 21, 6]); line(c, [9, 6, 9, 3, 15, 3, 15, 6]); line(c, [5.5, 6, 6.5, 21, 17.5, 21, 18.5, 6]); line(c, [10, 10, 10, 17]); line(c, [14, 10, 14, 17]) },
        "grid":     (c) => { c.strokeRect(3.5, 3.5, 7, 7); c.strokeRect(13.5, 3.5, 7, 7); c.strokeRect(3.5, 13.5, 7, 7); c.strokeRect(13.5, 13.5, 7, 7) },
        "list":     (c, ink, acc) => { c.fillStyle = acc; c.fillRect(3, 5, 3, 3); c.fillRect(3, 11, 3, 3); c.fillRect(3, 17, 3, 3); line(c, [9, 6.5, 21, 6.5]); line(c, [9, 12.5, 21, 12.5]); line(c, [9, 18.5, 21, 18.5]) },
        "back":     (c) => { line(c, [14, 5, 7, 12, 14, 19]); line(c, [7, 12, 20, 12]) },
        "forward":  (c) => { line(c, [10, 5, 17, 12, 10, 19]); line(c, [4, 12, 17, 12]) },
        "up":       (c) => { line(c, [5, 11, 12, 4, 19, 11]); line(c, [12, 4, 12, 20]) },
        "copy":     (c, ink, acc) => { c.strokeRect(8, 8, 12, 13); line(c, [5, 16, 4, 16, 4, 3, 16, 3, 16, 5]) },
        "cut":      (c, ink, acc) => { ring(c, 6.5, 17.5, 3); ring(c, 17.5, 17.5, 3); line(c, [8.5, 15, 18, 3]); line(c, [15.5, 15, 6, 3]) },
        "paste":    (c, ink, acc) => { c.strokeRect(4.5, 5, 15, 16.5); c.fillStyle = acc; c.fillRect(8.5, 3, 7, 4); line(c, [8, 12, 16, 12]); line(c, [8, 16, 13, 16]) },
        "edit":     (c, ink, acc) => { line(c, [4, 20, 5, 15, 16, 4, 20, 8, 9, 19, 4, 20]); c.fillStyle = acc; poly(c, [4, 20, 5, 15, 9, 19]) },
        "drive":    (c, ink, acc) => { c.strokeRect(2.5, 7, 19, 10); c.fillStyle = acc; dot(c, 17.5, 12, 1.8); line(c, [5.5, 12, 12, 12]) },
        "star":     (c, ink, acc) => { poly(c, [12, 2.5, 14.6, 9, 21.5, 9.3, 16.1, 13.6, 18, 20.5, 12, 16.5, 6, 20.5, 7.9, 13.6, 2.5, 9.3, 9.4, 9]) },
        "folder-line": (c, ink, acc) => { c.fillStyle = Qt.rgba(acc.r, acc.g, acc.b, 0.14); poly(c, [2, 5, 9, 5, 11, 8, 22, 8, 22, 20, 2, 20]); line(c, [2, 5, 9, 5, 11, 8, 22, 8, 22, 20, 2, 20, 2, 5]); c.fillStyle = acc; c.fillRect(4, 10.5, 6, 1.6) },
        "file":     (c, ink, acc) => { line(c, [5, 2.5, 14, 2.5, 19, 7.5, 19, 21.5, 5, 21.5, 5, 2.5]); line(c, [14, 2.5, 14, 7.5, 19, 7.5]) },
        "hidden":   (c, ink, acc) => { c.beginPath(); c.moveTo(2, 12); c.quadraticCurveTo(12, 2, 22, 12); c.quadraticCurveTo(12, 22, 2, 12); c.stroke(); dot(c, 12, 12, 3); line(c, [4, 20, 20, 4]) }
    })
}
