pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Tiny UI sounds, synthesised for Roamsa (no samples borrowed from anywhere).
// Turn them off in Studio → Desktop.
Singleton {
    id: root

    function play(name) {
        if (!Settings.sounds) return
        const file = Quickshell.shellDir + "/sounds/" + name + ".wav"
        Quickshell.execDetached(["sh", "-c", `pw-play --volume 0.5 "${file}" 2>/dev/null || paplay "${file}"`])
    }

    property string lastOpen: ""
    Connections {
        target: Panels
        function onOpenChanged() {
            if (Panels.open !== "" && root.lastOpen === "") root.play("open")
            else if (Panels.open === "" && root.lastOpen !== "") root.play("close")
            root.lastOpen = Panels.open
        }
        function onStudioChanged() { if (Panels.studio) root.play("open") }
        function onMonitorChanged() { if (Panels.monitor) root.play("open") }
    }
    Connections {
        target: Notifs
        function onArrived() { if (!Settings.dnd) root.play("pop") }
    }
    Connections {
        target: Session
        function onLockedChanged() { root.play(Session.locked ? "lock" : "unlock") }
    }
    Connections {
        target: Settings
        function onDarkChanged() { root.play("tick") }
        function onPaletteChanged() { root.play("tick") }
        function onWallpaperSeedChanged() { root.play("tick") }
    }
}
