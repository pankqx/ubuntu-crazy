import QtQuick
import qs.config

// A thick printed bar with a geometric handle. Drag, click or scroll.
Item {
    id: root

    property real value: 0.5            // 0..1
    property color fill: Theme.hero
    property string icon: ""
    property string handle: "circle"    // any Geo kind
    signal moved(real value)

    implicitHeight: 40
    implicitWidth: 240

    function setFromX(px) {
        const v = Math.max(0, Math.min(1, (px - track.x) / track.width))
        root.value = v
        root.moved(v)
    }

    Glyph {
        id: ico
        visible: root.icon !== ""
        name: root.icon
        size: 22
        anchors.verticalCenter: parent.verticalCenter
    }

    Rectangle {
        id: track
        visible: !Theme.cyber
        x: ico.visible ? ico.width + 12 : 0
        width: root.width - x
        height: 18
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.surfaceAlt
        border.color: Theme.outline
        border.width: Theme.stroke

        Rectangle {
            x: Theme.stroke
            y: Theme.stroke
            height: parent.height - 2 * Theme.stroke
            width: Math.max(0, (parent.width - 2 * Theme.stroke) * root.value)
            color: root.fill
            Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
        }
        // tick marks every 25%, like a ruler
        Repeater {
            model: 3
            Rectangle {
                width: 2; height: 6
                color: Theme.outline
                opacity: 0.5
                x: (index + 1) * track.width / 4
                y: track.height - 6 - Theme.stroke
            }
        }
    }

    // OVERCLOCK: a segmented meter, like an RGB controller
    Row {
        id: segs
        visible: Theme.cyber
        x: track.x
        width: track.width
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3
        readonly property int count: 24
        Repeater {
            model: segs.count
            Rectangle {
                required property int index
                readonly property bool lit: (index + 0.5) / segs.count <= root.value
                width: (segs.width - (segs.count - 1) * 3) / segs.count
                height: lit ? 14 : 8
                anchors.verticalCenter: parent.verticalCenter
                color: lit ? root.fill : Theme.alpha(Theme.ink, 0.14)
                opacity: lit ? 0.35 + 0.65 * (index + 1) / Math.max(1, Math.round(root.value * segs.count)) : 1
                Behavior on height { NumberAnimation { duration: 90 } }
            }
        }
    }

    Geo {
        id: knob
        visible: !Theme.cyber
        kind: root.handle
        width: 30; height: 30
        fill: Theme.surface
        stroke: Theme.outline
        strokeWidth: Theme.stroke
        anchors.verticalCenter: track.verticalCenter
        x: track.x + track.width * root.value - width / 2
        rotation: root.value * 180
        scale: drag.pressed ? 1.2 : 1
        Behavior on x { enabled: !drag.pressed; NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 3 } }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        anchors.leftMargin: track.x
        cursorShape: Qt.PointingHandCursor
        onPressed: e => root.setFromX(e.x + track.x)
        onPositionChanged: e => { if (pressed) root.setFromX(e.x + track.x) }
        onWheel: w => {
            const v = Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05)))
            root.value = v
            root.moved(v)
        }
    }
}
