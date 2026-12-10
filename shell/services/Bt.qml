pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: available && adapter.enabled
    readonly property var connected: Bluetooth.devices.values.filter(d => d.connected)
    readonly property string summary: !available ? "No adapter"
                                    : !enabled ? "Off"
                                    : connected.length === 1 ? connected[0].name
                                    : connected.length > 1 ? connected.length + " devices" : "On"

    function toggle() { if (available) adapter.enabled = !adapter.enabled }
    function openSettings() { Quickshell.execDetached(["sh", "-c", "blueman-manager || gnome-control-center bluetooth"]) }
}
