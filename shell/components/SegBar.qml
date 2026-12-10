import QtQuick
import qs.config

// A segmented level bar: lit segments up to `value`, the last ones turn
// warning/danger colours past the thresholds.
Item {
    id: root
    property real value: 0.5            // 0..1
    property int segments: 32
    property color color: Theme.hero
    property real warnAt: 0.75
    property real dangerAt: 0.9
    property real gap: 2
    implicitHeight: 10
    implicitWidth: 200

    property real shown: value
    Behavior on shown { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }

    Row {
        anchors.fill: parent
        spacing: root.gap
        Repeater {
            model: root.segments
            Rectangle {
                required property int index
                readonly property real at: (index + 1) / root.segments
                readonly property bool lit: at <= root.shown + 0.5 / root.segments
                width: (root.width - root.gap * (root.segments - 1)) / root.segments
                height: root.height
                color: !lit ? Theme.alpha(root.color, 0.1)
                     : at > root.dangerAt ? Theme.danger
                     : at > root.warnAt ? Theme.warn : root.color
            }
        }
    }
}
