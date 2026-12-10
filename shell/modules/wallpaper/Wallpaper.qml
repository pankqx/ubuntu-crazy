import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// The living wallpaper, one per monitor, on the background layer.
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.bg
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "roamsa-wallpaper"

        WallpaperArt { anchors.fill: parent }
    }
}
