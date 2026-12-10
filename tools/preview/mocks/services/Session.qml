pragma Singleton
import QtQuick
QtObject {
    property bool locked: false
    function lock() {}
    function logout() {}
    function suspend() {}
    function reboot() {}
    function poweroff() {}
    function rebootToFirmware() {}
}
