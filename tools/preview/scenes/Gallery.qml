import QtQuick
import qs.config
import qs.components

// Component gallery: every Roamsa building block on one sheet.
Rectangle {
    color: Theme.bg
    width: 1400; height: 900

    Txt {
        x: 40; y: 28
        text: "ROAMSA · Bauhaus Play"
        font.family: Theme.display
        font.pixelSize: 40
    }
    Txt {
        x: 42; y: 82
        text: "component sheet — " + Theme.p.name + (Theme.dark ? " · night" : " · day")
        color: Theme.inkSoft
        font.pixelSize: Theme.size.lg
    }

    // shapes
    Row {
        x: 40; y: 130; spacing: 18
        Repeater {
            model: Theme.shapeCycle
            Geo { kind: modelData; width: 64; height: 64; fill: Theme.accent(index); stroke: Theme.outline; strokeWidth: Theme.stroke }
        }
    }

    // mascot moods
    Row {
        x: 40; y: 230; spacing: 26
        Repeater {
            model: ["idle", "happy", "busy", "sleepy", "surprised"]
            Column {
                spacing: 4
                Mascot { mood: modelData; s: 96; animated: false }
                Txt { text: modelData; caps: true; font.pixelSize: Theme.size.xs; color: Theme.inkSoft; anchors.horizontalCenter: parent.horizontalCenter }
            }
        }
    }

    // icons
    Grid {
        x: 40; y: 420; columns: 10; spacing: 14
        Repeater {
            model: ["apps", "search", "wifi", "wifi-off", "volume", "mute", "mic", "bluetooth", "bell", "bell-off", "moon", "sun",
                    "power", "lock", "logout", "restart", "sleep", "settings", "palette", "pulse", "cpu", "gpu", "ram", "disk",
                    "net", "thermo", "battery", "bolt", "play", "pause", "next", "prev", "close", "plus", "check", "sparkle",
                    "shuffle", "kill", "folder", "terminal", "info", "eye", "sort", "camera", "notes", "shapes", "ethernet", "minus"]
            Rectangle {
                width: 52; height: 52
                color: Theme.surface
                border.color: Theme.outline; border.width: 2
                Glyph { anchors.centerIn: parent; name: modelData; size: 28; accent: Theme.accent(index) }
            }
        }
    }

    // controls
    Column {
        x: 40; y: 640; spacing: 18
        Row {
            spacing: 16
            TButton { text: "Open apps"; icon: "apps" }
            TButton { text: "Night"; icon: "moon"; active: true }
            TButton { text: "Shuffle art"; icon: "shuffle"; tint: Theme.yellow }
            CircleButton { icon: "power" }
            CircleButton { icon: "settings"; active: true; activeColor: Theme.red }
            CircleButton { icon: "bell" }
        }
        Row {
            spacing: 24
            Toggle { checked: false }
            Toggle { checked: true }
            Toggle { checked: true; onColor: Theme.red }
            Slider { width: 280; value: 0.62; icon: "volume" }
            Slider { width: 280; value: 0.35; icon: "sun"; fill: Theme.yellow; handle: "square" }
        }
    }

    // data viz
    Row {
        x: 760; y: 130; spacing: 10
        Gauge { value: 0.42; label: "CPU"; color: Theme.red; width: 150; height: 150; sub: "52°C" }
        Gauge { value: 0.71; label: "RAM"; color: Theme.blue; marker: "circle"; width: 150; height: 150; sub: "11.2 / 16 GB" }
        Gauge { value: 0.18; label: "GPU"; color: Theme.yellow; marker: "triangle"; width: 150; height: 150; sub: "GTX 1650" }
    }
    Column {
        x: 760; y: 310; spacing: 14
        Graph {
            width: 560; height: 110
            values: { const a = []; for (let i = 0; i < 60; i++) a.push(0.35 + 0.3 * Math.sin(i / 5) + 0.15 * Math.sin(i * 1.7)); return a }
            values2: { const a = []; for (let i = 0; i < 60; i++) a.push(0.6 + 0.1 * Math.cos(i / 7)); return a }
        }
        Graph {
            width: 560; height: 90; style: "blocks"; color: Theme.blue
            values: { const a = []; for (let i = 0; i < 60; i++) a.push(Math.abs(Math.sin(i / 4)) * 0.9); return a }
        }
    }

    Island {
        x: 760; y: 560; width: 560; height: 150
        Row {
            anchors.fill: parent; anchors.margins: 18; spacing: 16
            Geo { kind: "quarter"; width: 100; height: 100; fill: Theme.blue; stroke: Theme.outline; strokeWidth: Theme.stroke }
            Column {
                spacing: 4
                Txt { text: "Island surface"; weight: Font.Bold; font.pixelSize: Theme.size.xl }
                Txt { text: "Thick outline · hard shadow · no blur"; color: Theme.inkSoft }
                Txt { text: "designed by K S Pankaj"; caps: true; font.pixelSize: Theme.size.xs; color: Theme.red; weight: Font.Bold }
            }
        }
    }
}
