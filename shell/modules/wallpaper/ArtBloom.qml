import QtQuick
import qs.config
import qs.components

// "Bloom" — a calm, minimal poster: giant shapes leaning in from the edges,
// breathing very slowly. Good for focus.
Item {
    id: root
    property int seed: 7
    property bool animated: true

    readonly property real m: Math.min(width, height)
    property real breath: 0
    SequentialAnimation on breath {
        running: root.animated
        loops: Animation.Infinite
        NumberAnimation { to: 1; duration: Theme.ms(7000); easing.type: Easing.InOutSine }
        NumberAnimation { to: 0; duration: Theme.ms(7000); easing.type: Easing.InOutSine }
    }
    readonly property int k: seed % 4

    Rectangle { anchors.fill: parent; color: Theme.bg }

    Geo { // giant semicircle rising from the bottom left
        kind: "semicircle"
        width: root.m * 1.1; height: width / 2
        x: -root.m * 0.18; y: root.height - height + root.m * 0.06 * root.breath
        fill: Theme.accent(root.k)
    }
    Geo { // quarter circle hanging from the top right
        kind: "quarter"
        width: root.m * 0.62; height: width
        x: root.width - width; y: 0
        rotation: 90
        transformOrigin: Item.Center
        fill: Theme.accent(root.k + 2)
        scale: 1 + 0.03 * root.breath
    }
    Geo { // triangle standing in the middle
        kind: "triangle"
        width: root.m * 0.34; height: width * 0.9
        x: root.width * 0.52; y: root.height * 0.42
        rotation: -6 + 4 * root.breath
        fill: Theme.accent(root.k + 1)
        stroke: Theme.outline; strokeWidth: 6
    }
    Rectangle { // a small black disc, like a full stop
        width: root.m * 0.07; height: width; radius: width / 2
        x: root.width * 0.38; y: root.height * 0.3 - root.m * 0.02 * root.breath
        color: Theme.ink
    }
    Repeater { // three thin rules
        model: 3
        Rectangle {
            required property int index
            width: root.width * (0.2 + index * 0.06); height: 5
            x: root.width * 0.08; y: root.height * (0.18 + index * 0.035)
            color: Theme.ink
        }
    }
}
