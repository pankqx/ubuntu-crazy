pragma Singleton
import QtQuick
import Quickshell

// Which overlay is open right now. Only one big overlay at a time, like a
// real OS: opening the launcher closes the control centre, and so on.
Singleton {
    id: root

    property string open: ""          // "", "launcher", "control", "power", "studio", "about"
    property bool monitor: false      // the task manager is a normal window, not an overlay
    property string osd: ""           // "", "volume", "brightness"
    property real osdValue: 0

    function toggle(name) { open = (open === name) ? "" : name }
    function show(name)   { open = name }
    function close()      { open = "" }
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
