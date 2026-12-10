pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property real percent: 0.78
    property bool charging: false
    property bool onBattery: true
    property bool low: false
    property string timeLeft: "3h 12m left"
    property var profiles: ["power-saver", "balanced", "performance"]
    property string profile: "balanced"
    function setProfile(p) { profile = p }
}
