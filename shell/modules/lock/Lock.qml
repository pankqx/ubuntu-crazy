import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.config
import qs.services

// Session lock using the Wayland ext-session-lock protocol: if the shell ever
// crashed while locked, Hyprland keeps the screen locked (secure by design).
Scope {
    id: root

    property string pending: ""
    property int failures: 0
    property bool unlocking: false

    WlSessionLock {
        id: lock
        locked: Session.locked

        WlSessionLockSurface {
            color: Theme.bg
            LockContent {
                id: content
                anchors.fill: parent
                busy: pam.active
                unlocking: root.unlocking
                onSubmit: pw => { root.pending = pw; pam.start() }
                Component.onCompleted: focusInput()
                Connections {
                    target: root
                    function onFailuresChanged() { content.shake() }
                }
            }
        }
    }

    PamContext {
        id: pam
        configDirectory: Quickshell.shellDir + "/pam"
        config: "roamsa-lock"
        onResponseRequiredChanged: {
            if (!responseRequired) return
            respond(root.pending)
            root.pending = ""
        }
        onCompleted: result => {
            if (result === PamResult.Success) {
                root.unlocking = true
                unlockDelay.restart()
            } else {
                root.failures++
            }
        }
    }
    Timer {
        id: unlockDelay
        interval: Theme.med
        onTriggered: { Session.locked = false; root.unlocking = false }
    }

    // lock after 10 idle minutes
    IdleMonitor {
        timeout: 600
        respectInhibitors: true
        onIsIdleChanged: if (isIdle) Session.lock()
    }

    // lock before the laptop sleeps (lid close, power button...)
    Process {
        running: true
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("PrepareForSleep") && line.includes("true")) Session.lock()
            }
        }
    }
}
