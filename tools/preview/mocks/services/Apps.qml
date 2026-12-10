pragma Singleton
import QtQuick
QtObject {
    id: root
    function mk(id, name, cats, generic) { return { id: id, name: name, categories: cats, genericName: generic, comment: "", icon: "", keywords: [] } }
    property var all: [
        mk("code", "Visual Studio Code", ["Development"], "Code Editor"),
        mk("firefox", "Firefox", ["Network"], "Web Browser"),
        mk("kitty", "kitty", ["System"], "Terminal"),
        mk("org.gnome.Nautilus", "Files", ["System", "Utility"], "File Manager"),
        mk("spotify", "Spotify", ["AudioVideo"], "Music"),
        mk("gimp", "GIMP", ["Graphics"], "Image Editor"),
        mk("libreoffice-writer", "LibreOffice Writer", ["Office"], "Word Processor"),
        mk("obs", "OBS Studio", ["AudioVideo"], "Screen Recorder"),
        mk("org.gnome.TextEditor", "Text Editor", ["Utility"], "Notes"),
        mk("discord", "Discord", ["Network"], "Chat"),
        mk("vlc", "VLC", ["AudioVideo"], "Media Player"),
        mk("android-studio", "Android Studio", ["Development"], "IDE"),
        mk("postman", "Postman", ["Development"], "API Client"),
        mk("inkscape", "Inkscape", ["Graphics"], "Vector Art"),
        mk("org.gnome.Calculator", "Calculator", ["Utility"], "Calculator"),
        mk("steam", "Steam", ["Game"], "Games"),
        mk("roamsa-pulse", "Roamsa Pulse", ["System"], "Task Manager"),
        mk("roamsa-studio", "Roamsa Studio", ["System"], "Settings"),
        mk("obsidian", "Obsidian", ["Office"], "Notes"),
        mk("blender", "Blender", ["Graphics"], "3D")
    ]
    property var counts: ({ "code": 9, "firefox": 7, "kitty": 5 })
    property var categories: [
        { key: "all", label: "All", shape: "circle" }, { key: "frequent", label: "Frequent", shape: "diamond" },
        { key: "Development", label: "Code", shape: "square" }, { key: "Network", label: "Web", shape: "triangle" },
        { key: "AudioVideo", label: "Media", shape: "semicircle" }, { key: "Graphics", label: "Art", shape: "quarter" },
        { key: "Office", label: "Office", shape: "square" }, { key: "Game", label: "Play", shape: "triangle" },
        { key: "System", label: "System", shape: "circle" }, { key: "Utility", label: "Tools", shape: "diamond" }
    ]
    function search(q, cat) {
        q = (q || "").toLowerCase()
        let l = all
        if (cat && cat !== "all" && cat !== "frequent") l = l.filter(e => e.categories.includes(cat))
        if (cat === "frequent") l = l.filter(e => counts[e.id])
        return l.filter(e => !q || e.name.toLowerCase().includes(q))
    }
    function launch(e) {}
    function byId(id) { return all.find(e => e.id === id) }
    property var pinned: ["org.gnome.Nautilus", "firefox", "kitty", "code", "spotify", "roamsa-pulse"].map(id => all.find(e => e.id === id))
    function isPinned(e) { return true }
    function togglePin(e) {}
    function iconFor(e) { return "" }
}
