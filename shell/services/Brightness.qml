pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Screen brightness through brightnessctl (works on Intel and NVIDIA laptops).
Singleton {
    id: root

    property real value: 0.6
    property bool available: false

    function set(v) {
        v = Math.max(0.02, Math.min(1, v))
        root.value = v
        setter.command = ["brightnessctl", "-q", "set", Math.round(v * 100) + "%"]
        setter.running = true
        Panels.flashOsd("brightness", v)
    }
    function step(d) { set(value + d) }

    Process {
        id: reader
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                // "intel_backlight,backlight,12000,50%,24000"
                const parts = text.trim().split(",")
                if (parts.length >= 5) {
                    root.available = true
                    root.value = parseInt(parts[2]) / Math.max(1, parseInt(parts[4]))
                }
            }
        }
    }

    Process { id: setter }

    Timer {
        interval: 4000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: reader.running = true
    }

}
