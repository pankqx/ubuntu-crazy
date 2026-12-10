pragma Singleton
import QtQuick
QtObject {
    property real volume: 0.64
    property bool muted: false
    property bool micMuted: false
    property bool ready: true
    property string device: "Speakers · Realtek"
    function setVolume(v) { volume = v }
    function step(d) { volume += d }
    function toggleMute() { muted = !muted }
    function toggleMic() { micMuted = !micMuted }
}
