pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Everything you can customise in Roamsa Studio lives here and is saved to
// ~/.config/roamsa/settings.json. Edit the file by hand and the shell picks
// the change up instantly (the file is watched).
Singleton {
    id: root

    property alias skin:              adapter.skin
    property alias neon:              adapter.neon
    property alias wallpaperCyber:    adapter.wallpaperCyber
    property alias showHud:           adapter.showHud
    property alias aiEnabled:         adapter.aiEnabled
    property alias aiFastUrl:         adapter.aiFastUrl
    property alias aiFastModel:       adapter.aiFastModel
    property alias aiDeepUrl:         adapter.aiDeepUrl
    property alias aiDeepEnabled:     adapter.aiDeepEnabled
    property alias aiOpsFeed:         adapter.aiOpsFeed
    property alias aiOpsMinutes:      adapter.aiOpsMinutes
    property alias filesView:         adapter.filesView
    property alias filesHidden:       adapter.filesHidden
    property alias palette:           adapter.palette
    property alias dark:              adapter.dark
    property alias heroAccent:        adapter.heroAccent
    property alias motion:            adapter.motion
    property alias wallpaper:         adapter.wallpaper
    property alias wallpaperSeed:     adapter.wallpaperSeed
    property alias wallpaperAnimated: adapter.wallpaperAnimated
    property alias dockAutohide:      adapter.dockAutohide
    property alias showWidgets:       adapter.showWidgets
    property alias mascot:            adapter.mascot
    property alias clock24:           adapter.clock24
    property alias userName:          adapter.userName
    property alias pinnedApps:        adapter.pinnedApps
    property alias dnd:               adapter.dnd
    property alias gaps:              adapter.gaps
    property alias borderSize:        adapter.borderSize
    property alias sounds:            adapter.sounds

    readonly property string dir: Quickshell.env("HOME") + "/.config/roamsa"

    FileView {
        id: file
        path: root.dir + "/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter()
        }

        JsonAdapter {
            id: adapter
            property string skin: "overclock"          // "overclock" | "bauhaus"
            property string neon: "ice"                // ice | toxic | crimson
            property string wallpaperCyber: "hexradar" // hexradar | circuit | datarain | reactor
            property bool showHud: true
            property bool aiEnabled: true
            property string aiFastUrl: "http://127.0.0.1:11434"   // Ollama (fast brain)
            property string aiFastModel: ""                       // "" = pick automatically
            property string aiDeepUrl: "http://127.0.0.1:8090"    // llama-server (deep brain)
            property bool aiDeepEnabled: true
            property bool aiOpsFeed: true
            property int aiOpsMinutes: 5
            property string filesView: "grid"       // grid | list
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
            property var pinnedApps: ["org.gnome.Nautilus", "firefox_firefox", "firefox", "kitty",
                                      "code", "org.gnome.TextEditor", "roamsa-pulse"]
            property bool dnd: false
            property int gaps: 10
            property int borderSize: 3
            property bool sounds: true
        }
    }
}
