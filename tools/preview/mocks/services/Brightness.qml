pragma Singleton
import QtQuick
QtObject {
    property real value: 0.72
    property bool available: true
    function set(v) { value = v }
    function step(d) { value += d }
}
