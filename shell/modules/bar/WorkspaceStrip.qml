import QtQuick
import qs.config
import qs.components
import qs.services

// Workspaces as a row of Bauhaus shapes. Each workspace keeps its own shape and
// colour forever (1 = red circle, 2 = yellow square, 3 = blue triangle...).
//   empty → outline · has windows → filled ink · focused → big, coloured, spun
Row {
    id: root
    spacing: 6

    Repeater {
        model: Compositor.workspaces

        Item {
            id: slot
            required property var modelData
            required property int index
            readonly property bool focused: modelData.focused
            readonly property color tone: Theme.accent(modelData.id - 1)
            width: Theme.cyber ? (focused ? 52 : 30) : (focused ? 40 : 26)
            height: 34
            Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }

            // OVERCLOCK: hex-numbered tags  ▸01  02  03
            Item {
                visible: Theme.cyber
                anchors.fill: parent
                anchors.topMargin: 5; anchors.bottomMargin: 5
                ChamferRect {
                    anchors.fill: parent
                    cut: 6
                    brackets: false
                    scanlines: false
                    glow: slot.focused
                    fill: slot.focused ? Theme.hero : slot.modelData.occupied ? Theme.alpha(Theme.hero, 0.12) : "transparent"
                    stroke: slot.focused ? Theme.hero : slot.modelData.occupied ? Theme.alpha(Theme.hero, 0.5) : Theme.alpha(Theme.hero, 0.2)
                }
                Txt {
                    anchors.centerIn: parent
                    text: (slot.focused ? "▸" : "") + String(slot.modelData.id).padStart(2, "0")
                    numeric: true
                    font.pixelSize: 12
                    weight: Font.Bold
                    color: slot.focused ? Theme.bg : slot.modelData.occupied ? Theme.hero : Theme.inkFaint
                }
                SequentialAnimation on opacity {
                    running: slot.modelData.urgent && !slot.focused
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.2; duration: 250 }
                    NumberAnimation { to: 1; duration: 250 }
                }
            }

            Geo {
                id: shape
                visible: !Theme.cyber
                anchors.centerIn: parent
                kind: Theme.shapeFor(slot.modelData.id - 1)
                width: slot.focused ? 26 : (slot.modelData.occupied ? 15 : 13)
                height: width
                fill: slot.focused ? slot.tone : (slot.modelData.occupied ? Theme.ink : "transparent")
                stroke: Theme.outline
                strokeWidth: slot.focused ? Theme.stroke : 2.2
                rotation: slot.focused ? 360 : 0
                Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.4 } }
                Behavior on rotation { NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
                Behavior on fill { ColorAnimation { duration: Theme.fast } }

                // urgent workspaces wobble until you visit them
                SequentialAnimation on scale {
                    running: slot.modelData.urgent && !slot.focused
                    loops: Animation.Infinite
                    NumberAnimation { to: 1.35; duration: 260; easing.type: Easing.OutQuad }
                    NumberAnimation { to: 1.0; duration: 420; easing.type: Easing.OutBounce }
                    PauseAnimation { duration: 400 }
                }
            }

            // little window-count ticks under the focused one
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                spacing: 2
                visible: slot.focused && !Theme.cyber
                Repeater {
                    model: Math.min(4, slot.modelData.windows)
                    Rectangle { width: 4; height: 4; color: Theme.ink }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Compositor.goTo(slot.modelData.id)
            }
        }
    }

    // scroll anywhere on the strip to flip through workspaces
    WheelHandler {
        onWheel: e => e.angleDelta.y > 0 ? Compositor.prev() : Compositor.next()
    }
}
