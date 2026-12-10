pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    property bool locked: false

    function lock() { root.locked = true }
    function logout() { Compositor.exit() }
    function suspend() { root.locked = true; Quickshell.execDetached(["systemctl", "suspend"]) }
    function reboot() { Quickshell.execDetached(["systemctl", "reboot"]) }
    function poweroff() { Quickshell.execDetached(["systemctl", "poweroff"]) }
    function rebootToFirmware() { Quickshell.execDetached(["systemctl", "reboot", "--firmware-setup"]) }
}
