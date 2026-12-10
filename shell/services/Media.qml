pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Whatever is playing (Spotify, YouTube in a browser, VLC...) via MPRIS.
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool active: !!player
    readonly property string title: player ? (player.trackTitle || "Unknown track") : ""
    readonly property string artist: player ? (player.trackArtist || player.identity || "") : ""
    readonly property string art: player ? (player.trackArtUrl || "") : ""
    readonly property bool playing: !!player && player.isPlaying
    readonly property real progress: player && player.lengthSupported && player.length > 0 ? player.position / player.length : 0

    function toggle() { if (player && player.canTogglePlaying) player.togglePlaying() }
    function next() { if (player && player.canGoNext) player.next() }
    function previous() { if (player && player.canGoPrevious) player.previous() }

    // keep position ticking while something plays
    Timer {
        interval: 1000; repeat: true
        running: root.playing
        onTriggered: if (root.player) root.player.positionChanged()
    }
}
