pragma Singleton
import QtQuick

// Preview stand-in for shell/config/Settings.qml (same properties, no file IO).
QtObject {
    property string skin: "overclock"
    property string neon: "ice"
    property string wallpaperCyber: "hexradar"
    property bool showHud: true
    property bool aiEnabled: true
    property string aiFastUrl: "http://127.0.0.1:11434"
    property string aiFastModel: ""
    property string aiDeepUrl: "http://127.0.0.1:8090"
    property bool aiDeepEnabled: true
    property bool aiOpsFeed: true
    property int aiOpsMinutes: 5
    property string filesView: "grid"
    property bool filesHidden: false
    property string palette: "primary"
    property bool dark: false
    property int heroAccent: 2
    property string motion: "play"
    property string wallpaper: "composition"
    property int wallpaperSeed: 7
    property bool wallpaperAnimated: true
    property bool dockAutohide: false
    property bool showWidgets: true
    property bool mascot: true
    property bool clock24: false
    property string userName: "Pankaj"
    property var pinnedApps: ["org.gnome.Nautilus", "firefox", "kitty", "code", "org.gnome.TextEditor", "roamsa-pulse"]
    property bool dnd: false
    property int gaps: 10
    property int borderSize: 3
    property bool sounds: true
    readonly property string dir: "/tmp/roamsa-preview"
}
