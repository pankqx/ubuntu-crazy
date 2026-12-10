pragma Singleton
import QtQuick
QtObject {
    property bool active: true
    property string title: "Kesariya"
    property string artist: "Arijit Singh · Spotify"
    property string art: ""
    property bool playing: true
    property real progress: 0.38
    function toggle() { playing = !playing }
    function next() {}
    function previous() {}
}
