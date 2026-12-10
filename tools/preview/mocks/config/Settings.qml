pragma Singleton
import QtQuick

// Preview stand-in for shell/config/Settings.qml (same properties, no file IO).
QtObject {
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
