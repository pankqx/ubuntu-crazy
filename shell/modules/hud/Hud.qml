import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

// OVERCLOCK's full-cockpit HUD, on the primary screen, below every window.
// It sits under the bar (respecting its zone) and lets every click through.
Variants {
    model: Theme.cyber && Settings.showHud ? Quickshell.screens.slice(0, 1) : []

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: 0
        color: "transparent"
        mask: Region {}
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "roamsa-hud"

        // the HUD only asks for the costly feeds while it is on screen
        Component.onCompleted: { Stats.hudProcs = true; SysLog.active++ }
        Component.onDestruction: { Stats.hudProcs = false; SysLog.active-- }

        HudContent {
            anchors.fill: parent
            anchors.margins: 24
            anchors.topMargin: Theme.gap
            animated: Settings.wallpaperAnimated
        }
    }
}
