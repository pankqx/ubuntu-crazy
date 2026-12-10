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

    Geo {
        id: knob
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
