import QtQuick
import qs.config

// A switch.
//   Bauhaus: an ink square rolls right and becomes a coloured circle.
//   OVERCLOCK: a neon bar slides across a cut-corner track, segments light up.
Item {
    id: root

    property bool checked: false
    property color onColor: Theme.hero
    signal toggled(bool checked)

    implicitWidth: 58
    implicitHeight: Theme.cyber ? 26 : 32

    // ── Bauhaus ─────────────────────────────────────────────────────────────
    Item {
        anchors.fill: parent
        visible: !Theme.cyber
        Rectangle {
            anchors.fill: parent
            color: root.checked ? Theme.alpha(root.onColor, 0.22) : Theme.surfaceAlt
            border.color: Theme.outline
            border.width: Theme.stroke
            Behavior on color { ColorAnimation { duration: Theme.med } }
        }
        Rectangle {
            width: root.height - 12
            height: width
            y: 6
            x: root.checked ? root.width - width - 6 : 6
            radius: root.checked ? width / 2 : 0
            rotation: root.checked ? 180 : 0
            color: root.checked ? root.onColor : Theme.ink
            border.color: Theme.outline
            border.width: root.checked ? 2 : 0
            antialiasing: true
            Behavior on x { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.4 } }
            Behavior on radius { NumberAnimation { duration: Theme.med } }
            Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
            Behavior on color { ColorAnimation { duration: Theme.med } }
        }
    }

    // ── OVERCLOCK ───────────────────────────────────────────────────────────
    Item {
        anchors.fill: parent
        visible: Theme.cyber
        ChamferRect {
            anchors.fill: parent
            cut: 7
            fill: Theme.alpha(Theme.surfaceSunk, 0.9)
            stroke: root.checked ? root.onColor : Theme.outline
            brackets: false
            glow: root.checked
            accent: root.onColor
            scanlines: false
        }
        Row {
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: 6
                Rectangle {
                    required property int index
                    width: 5; height: 10
                    color: root.checked && index >= 3 ? root.onColor : Theme.alpha(Theme.ink, root.checked ? 0.15 : 0.25)
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                }
            }
        }
        Rectangle {
            width: 20; height: root.height - 8
            y: 4
            x: root.checked ? root.width - width - 4 : 4
            color: root.checked ? root.onColor : Theme.inkSoft
            Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: Theme.fast } }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: { root.checked = !root.checked; root.toggled(root.checked) }
    }
}
