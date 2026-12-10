pragma Singleton
import QtQuick
import Quickshell

// Which overlay is open right now. Only one big overlay at a time, like a
// real OS: opening the launcher closes the control centre, and so on.
// Pulse (task manager) and Studio (settings) are normal windows, so they have
// their own flags and can stay open alongside everything else.
Singleton {
    id: root

    property string open: ""          // "", "launcher", "control", "power"
    property bool monitor: false      // Roamsa Pulse window
    property bool studio: false       // Roamsa Studio window
    property bool files: false        // Roamsa Files window
    property string filesPath: ""     // set to open Files at a folder
    property string osd: ""           // "", "volume", "mute", "brightness"
    property real osdValue: 0

    // when a click outside closes an overlay, the same click often lands on
    // the button that opened it; remember the close so it doesn't reopen
    property string lastAutoClosed: ""
    property double lastAutoClosedAt: 0

    function show(name) {
        if (name === "studio") { studio = true; open = ""; return }
        if (name === "pulse") { monitor = true; open = ""; return }
        if (name === "files") { files = true; open = ""; return }
        open = name
    }
    function toggle(name) {
        if (name === "studio") { studio = !studio; return }
        if (name === "pulse") { monitor = !monitor; return }
        if (name === "files") { files = !files; return }
        if (open === name) { open = ""; return }
        if (lastAutoClosed === name && Date.now() - lastAutoClosedAt < 300) return
        open = name
    }
    function close() { open = "" }
    function autoClose(name) {
        if (open !== name) return
        lastAutoClosed = name
        lastAutoClosedAt = Date.now()
        open = ""
    }
    function isOpen(name) { return open === name }

    function flashOsd(kind, value) {
        osd = kind
        osdValue = value
        osdTimer.restart()
    }

    property Timer osdTimer: Timer {
        interval: 1400
        onTriggered: root.osd = ""
    }
}
