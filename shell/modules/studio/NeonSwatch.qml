import QtQuick
import qs.config
import qs.components

// One OVERCLOCK neon palette as a little glowing card.
Item {
    id: root
    property string key: "ice"
    readonly property var pal: Theme.neons[key]
    readonly property bool current: Theme.neonKey === key
    implicitWidth: 230
    implicitHeight: 150

    ChamferRect {
        anchors.fill: parent
        fill: root.pal.bg
        stroke: root.current ? root.pal.c1 : Qt.rgba(1, 1, 1, 0.15)
        accent: root.pal.c1
        hot: root.current || mouse.containsMouse
        cut: 16
    }
    // a tiny scope line in the palette's colours
    Canvas {
        x: 14; y: 16; width: parent.width - 28; height: 54
        onPaint: {
            const c = getContext("2d"); c.reset()
            const cols = [root.pal.c1, root.pal.c2, root.pal.c3]
            for (let k = 0; k < 3; k++) {
                c.strokeStyle = cols[k]; c.lineWidth = k === 0 ? 2 : 1.2
                c.beginPath()
                for (let x = 0; x <= width; x += 4) {
                    const y = height / 2 + Math.sin(x / (14 + k * 9) + k * 2) * (height / 2 - 6) * (k === 0 ? 1 : 0.6)
                    if (x === 0) c.moveTo(x, y); else c.lineTo(x, y)
                }
                c.stroke()
            }
        }
    }
    Row {
        x: 14; y: 82
        spacing: 6
        Repeater {
            model: [root.pal.c1, root.pal.c2, root.pal.c3, root.pal.c4]
            Rectangle { required property var modelData; width: 34; height: 10; color: modelData }
        }
    }
    Txt {
        x: 14; y: 102
        text: root.pal.name.toUpperCase()
        font.family: Theme.display
        font.pixelSize: 22
        weight: Font.Bold
        font.letterSpacing: 4
        color: root.pal.c1
    }
    Txt {
        anchors.right: parent.right; anchors.rightMargin: 14
        y: 110
        visible: root.current
        text: "▸ ACTIVE"
        numeric: true; font.pixelSize: 10; color: root.pal.c1
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Settings.neon = root.key }
}
