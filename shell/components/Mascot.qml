import QtQuick
import qs.config

// The shell's companion: Roo in Bauhaus Play, the Sentinel AI core in
// OVERCLOCK. Same API either way: mood, s, animated, load, jump().
Item {
    id: root
    property string mood: "idle"
    property real s: 96
    property bool animated: true
    property real load: 0.2

    implicitWidth: Theme.cyber ? s : s
    implicitHeight: Theme.cyber ? s : s * 1.25

    function jump() { if (loader.item) loader.item.jump() }

    Loader {
        id: loader
        anchors.fill: parent
        sourceComponent: Theme.cyber ? sentinel : roo
    }
    Component { id: roo; Roo { mood: root.mood === "thinking" ? "surprised" : root.mood; s: root.s; animated: root.animated } }
    Component { id: sentinel; Sentinel { mood: root.mood; s: root.s; animated: root.animated; load: root.load } }
}
