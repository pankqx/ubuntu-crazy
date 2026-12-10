import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// The clock card + Roo, sitting on the wallpaper (below your windows).
// Bauhaus only: OVERCLOCK shows the full HUD (modules/hud) instead.
Variants {
    model: Settings.showWidgets && !Theme.cyber ? Quickshell.screens.slice(0, 1) : []

    PanelWindow {
        required property var modelData
        screen: modelData
        anchors { bottom: true; left: true }
        margins { left: 48; bottom: 150 }
        implicitWidth: clock.implicitWidth
        implicitHeight: clock.implicitHeight
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "roamsa-widgets"

        DesktopClock { id: clock; anchors.fill: parent }
    }
}
