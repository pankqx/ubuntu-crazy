pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Speaker + microphone through PipeWire. Volume changes from anywhere
// (keyboard keys, apps, the control centre) pop the on-screen display.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool ready: !!sink && !!sink.audio

    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false
    readonly property string device: sink ? (sink.nickname || sink.description || sink.name) : "No output"

    function setVolume(v) { if (ready) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1.5, v)) } }
    function step(d) { setVolume(volume + d) }
    function toggleMute() { if (ready) sink.audio.muted = !sink.audio.muted }
    function toggleMic() { if (source && source.audio) source.audio.muted = !source.audio.muted }

    // don't flash the OSD for the initial values at startup
    property bool armed: false
    onVolumeChanged: if (armed) Panels.flashOsd(muted ? "mute" : "volume", volume)
    onMutedChanged: if (armed) Panels.flashOsd(muted ? "mute" : "volume", volume)

    PwObjectTracker { objects: [root.sink, root.source] }

    Timer { interval: 1500; running: true; onTriggered: root.armed = true }

}
