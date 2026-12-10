import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { top: true; left: true; right: true }
        implicitHeight: content.implicitHeight + 6
        exclusiveZone: Theme.barHeight + 4
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "roamsa-bar"

        BarContent { id: content; anchors.fill: parent; window: win }
    }
}
