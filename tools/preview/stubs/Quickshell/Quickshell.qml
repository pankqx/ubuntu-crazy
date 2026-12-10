pragma Singleton
import QtQuick
// preview stub of the Quickshell global
QtObject {
    function iconPath(name, fallback) { return "" }
    function env(name) { return "" }
    function execDetached(cmd) {}
    property string shellDir: ""
    property var screens: []
}
