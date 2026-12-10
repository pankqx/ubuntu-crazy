pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// Overlays open on whichever monitor you're working on.
Singleton {
    readonly property var focused: {
        const name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0]
    }
}
