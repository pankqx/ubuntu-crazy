import QtQuick
import QtQuick.Shapes
import qs.config

// OVERCLOCK's panel shape: a rectangle with two 45° cut corners, a hairline
// neon edge, a soft glow, bright corner brackets and faint scanlines.
Item {
    id: root

    property color fill: Theme.alpha(Theme.surface, 0.92)
    property color stroke: Theme.outline
    property real strokeWidth: Theme.stroke
    property real cut: Theme.cut
    property bool glow: true
    property bool brackets: true
    property bool scanlines: width * height > 40000
    property color accent: Theme.hero
    property bool hot: false            // hover / focus: brighter edge and glow

    readonly property real w: width
    readonly property real h: height
    readonly property string path: {
        const c = Math.min(cut, w / 3, h / 3), s = strokeWidth / 2
        return `M ${c + s} ${s} L ${w - s} ${s} L ${w - s} ${h - c - s} L ${w - c - s} ${h - s} L ${s} ${h - s} L ${s} ${c + s} Z`
    }

    // glow: the same outline, wider and faint, drawn first
    Shape {
        anchors.fill: parent
        visible: root.glow
        preferredRendererType: Shape.CurveRenderer
        opacity: root.hot ? 0.9 : 0.55
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        ShapePath {
            fillColor: "transparent"
            strokeColor: Theme.alpha(root.accent, 0.22)
            strokeWidth: 7
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: root.path }
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: root.fill
            strokeColor: root.hot ? root.accent : root.stroke
            strokeWidth: root.strokeWidth
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: root.path }
        }
    }

    // scanlines (a 1×3 px tile), very faint
    Image {
        visible: root.scanlines
        anchors.fill: parent
        anchors.margins: 2
        source: "../assets/scan.png"
        fillMode: Image.Tile
        opacity: 0.5
        smooth: false
    }

    // corner brackets on the two square corners
    Item {
        visible: root.brackets
        anchors.fill: parent
        readonly property real len: Math.min(18, root.w / 6, root.h / 4)
        Rectangle { x: root.w - parent.len; y: 0; width: parent.len; height: 2; color: root.accent }
        Rectangle { x: root.w - 2; y: 0; width: 2; height: parent.len; color: root.accent }
        Rectangle { x: 0; y: root.h - 2; width: parent.len; height: 2; color: root.accent }
        Rectangle { x: 0; y: root.h - parent.len; width: 2; height: parent.len; color: root.accent }
    }
}
