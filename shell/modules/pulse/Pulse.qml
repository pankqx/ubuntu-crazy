import QtQuick
import Quickshell
import qs.config
import qs.services

// Roamsa Pulse as a normal window (Hyprland floats + centres it by title).
FloatingWindow {
    id: win
    title: "Roamsa Pulse"
    visible: Panels.monitor
    implicitWidth: 1240
    implicitHeight: 800
    minimumSize: Qt.size(1000, 680)
    color: Theme.bg
    onClosed: Panels.monitor = false
    onVisibleChanged: if (!visible) Panels.monitor = false

    Binding { target: Stats; property: "wantProcs"; value: Panels.monitor }

    PulseContent { anchors.fill: parent }
}
