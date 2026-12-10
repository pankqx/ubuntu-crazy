pragma Singleton
import QtQuick
QtObject {
    property bool wifiEnabled: true
    property bool connected: true
    property string kind: "wifi"
    property string name: "Hostel 5G"
    property real strength: 0.82
    property bool scanning: false
    property var networks: [
        { ssid: "Hostel 5G", signal: 0.82, secure: true, active: true },
        { ssid: "Pank's Phone", signal: 0.64, secure: true, active: false },
        { ssid: "Library-Guest", signal: 0.41, secure: false, active: false },
        { ssid: "JioFiber-2.4G", signal: 0.22, secure: true, active: false }
    ]
    function refresh() {}
    function toggleWifi() { wifiEnabled = !wifiEnabled }
    function scan() {}
    function connect(s) {}
    function openSettings() {}
}
