import QtQuick
import QtQuick.Shapes
import qs.config

// A single Bauhaus primitive: circle · square · triangle · semicircle ·
// quarter · wedge · diamond. Used for workspaces, wallpaper art, the mascot, tiles...
Item {
    id: root

    property string kind: "circle"
    property color fill: Theme.red
    property color stroke: "transparent"
    property real strokeWidth: 0
    implicitWidth: 24
    implicitHeight: 24

    readonly property bool usesRect: kind === "circle" || kind === "square"
    readonly property real sw: stroke.a > 0 ? strokeWidth : 0
    readonly property real w: width
    readonly property real h: height

    Rectangle {
        visible: root.usesRect
        anchors.fill: parent
        radius: root.kind === "circle" ? Math.min(width, height) / 2 : 0
        color: root.fill
        border.color: root.stroke
        border.width: root.sw
        antialiasing: true
    }

    Shape {
        visible: !root.usesRect
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.fill
            strokeColor: root.sw > 0 ? root.stroke : "transparent"
            strokeWidth: root.sw
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: {
                    const w = root.w, h = root.h, s = root.sw / 2
                    switch (root.kind) {
                    case "triangle":
                        return `M ${w / 2} ${s} L ${w - s} ${h - s} L ${s} ${h - s} Z`
                    case "semicircle":
                        return `M ${s} ${h - s} A ${w / 2 - s} ${h - 2 * s} 0 0 1 ${w - s} ${h - s} Z`
                    case "quarter":
                        return `M ${s} ${h - s} L ${s} ${s} A ${w - 2 * s} ${h - 2 * s} 0 0 1 ${w - s} ${h - s} Z`
                    case "wedge":
                        return `M ${s} ${s} L ${w - s} ${h - s} L ${s} ${h - s} Z`
                    case "diamond":
                        return `M ${w / 2} ${s} L ${w - s} ${h / 2} L ${w / 2} ${h - s} L ${s} ${h / 2} Z`
                    default:
                        return ""
                    }
                }
            }
        }
    }
}
