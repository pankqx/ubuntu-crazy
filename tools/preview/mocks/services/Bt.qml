pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property bool enabled: true
    property var connected: [{ name: "boAt Rockerz 450" }]
    property string summary: "boAt Rockerz 450"
    function toggle() { enabled = !enabled }
    function openSettings() {}
}
