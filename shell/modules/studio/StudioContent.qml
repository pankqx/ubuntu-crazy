import QtQuick
import qs.config
import qs.components
import qs.services
import qs.modules.wallpaper
import qs.modules.control

// ROAMSA STUDIO — every customisation in one place, applied live.
// Skin (OVERCLOCK / Bauhaus) · Look · Wallpaper · Motion · Desktop · Sentinel · About
Rectangle {
    id: root
    color: Theme.bg
    implicitWidth: 1100
    implicitHeight: 780

    property string section: "skin"
    readonly property var sections: [
        { key: "skin", label: "Skin", shape: "hex" },
        { key: "look", label: "Look", shape: "circle" },
        { key: "wallpaper", label: "Wallpaper", shape: "square" },
        { key: "motion", label: "Motion", shape: "triangle" },
        { key: "desktop", label: "Desktop", shape: "semicircle" },
        { key: "sentinel", label: "Sentinel", shape: "chevron" },
        { key: "about", label: "About", shape: "diamond" }
    ]
    readonly property var bauhausWalls: [
        { key: "composition", label: "Composition", note: "A tile poster that flips itself" },
        { key: "orbit", label: "Orbit", note: "Kandinsky's circles, drifting" },
        { key: "grid", label: "Grid", note: "Ink lines, repainting blocks" },
        { key: "bloom", label: "Bloom", note: "Calm giant shapes, for focus" }
    ]
    readonly property var cyberWalls: [
        { key: "hexradar", label: "Hex radar", note: "A sweeping radar over a hex mesh" },
        { key: "circuit", label: "Circuit", note: "A board with packets racing its traces" },
        { key: "datarain", label: "Data rain", note: "Falling hex. Look for a familiar name" },
        { key: "reactor", label: "Reactor", note: "Spins harder as the CPU works" }
    ]

    // ── header ──────────────────────────────────────────────────────────────
    Rectangle {
        id: head
        width: parent.width
        height: 110
        color: Theme.surface
        border.color: Theme.cyber ? Theme.line : Theme.outline
        border.width: Theme.cyber ? 1 : Theme.stroke

        Row {
            x: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 18
            Mascot { s: 70; mood: "happy"; visible: Settings.mascot }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Txt { text: Theme.cyber ? "STUDIO" : "Studio"; font.family: Theme.display; font.pixelSize: 36; weight: Font.Bold; font.letterSpacing: Theme.cyber ? 6 : 0; color: Theme.cyber ? Theme.hero : Theme.ink }
                Txt { text: Theme.cyber ? "CONFIGURE THE DECK // CHANGES APPLY LIVE" : "Make Roamsa yours. Everything changes live."; color: Theme.inkSoft; numeric: Theme.cyber; font.pixelSize: Theme.cyber ? 12 : Theme.size.md }
            }
        }
        Column {
            anchors.right: parent.right; anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Repeater {
                model: [
                    ["SKIN", Theme.cyber ? "OVERCLOCK" : "BAUHAUS"],
                    [Theme.cyber ? "NEON" : "PALETTE", Theme.cyber ? Theme.n.name.toUpperCase() : Theme.palettes[Theme.paletteKey].name.toUpperCase()],
                    ["SENTINEL", !Settings.aiEnabled ? "OFF" : Ai.online ? "ONLINE" : "NO BRAIN"]
                ]
                Row {
                    required property var modelData
                    anchors.right: parent.right
                    spacing: 10
                    Txt { text: parent.modelData[0]; numeric: true; font.pixelSize: 10; color: Theme.inkSoft }
                    Txt { text: parent.modelData[1]; numeric: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.cyber ? Theme.hero : Theme.ink }
                }
            }
        }
    }

    // ── section tabs ────────────────────────────────────────────────────────
    Item {
        id: tabs
        anchors.top: head.bottom
        width: parent.width
        height: 64
        Row {
            x: 32
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Repeater {
                model: root.sections
                Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool on: root.section === modelData.key
                    height: 44
                    width: tabRow.implicitWidth + 26
                    color: Theme.cyber ? (on ? Theme.alpha(Theme.hero, 0.16) : tabMouse.containsMouse ? Theme.alpha(Theme.hero, 0.06) : "transparent")
                                       : on ? Theme.accent(index) : (tabMouse.containsMouse ? Theme.surfaceAlt : Theme.surface)
                    border.color: Theme.cyber ? (on ? Theme.hero : Theme.line) : Theme.outline
                    border.width: Theme.cyber ? 1 : on ? Theme.stroke : 2
                    Rectangle { visible: Theme.cyber && on; anchors.bottom: parent.bottom; width: parent.width; height: 3; color: Theme.hero }
                    Row {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: 8
                        Geo { visible: !Theme.cyber; kind: modelData.shape; width: 14; height: 14; fill: on ? Theme.onColor(Theme.accent(index)) : Theme.accent(index); anchors.verticalCenter: parent.verticalCenter }
                        Txt { visible: Theme.cyber; text: String(index + 1).padStart(2, "0"); numeric: true; font.pixelSize: 11; color: on ? Theme.hero : Theme.inkSoft; anchors.verticalCenter: parent.verticalCenter }
                        Txt { text: modelData.label; caps: Theme.cyber; weight: Font.Bold; color: Theme.cyber ? (on ? Theme.hero : Theme.ink) : on ? Theme.onColor(Theme.accent(index)) : Theme.ink }
                    }
                    MouseArea { id: tabMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.section = modelData.key }
                }
            }
        }
    }

    Item {
        id: stage
        anchors.top: tabs.bottom
        anchors.topMargin: 14
        anchors.left: parent.left
        anchors.leftMargin: 32
        anchors.right: parent.right
        anchors.rightMargin: 32
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 26

        // ── skin ────────────────────────────────────────────────────────────
        Column {
            visible: root.section === "skin"
            width: parent.width
            spacing: 18
            Txt { text: "Two operating systems in one. Pick a skin."; weight: Font.Black; font.pixelSize: Theme.size.xl }
            Row {
                spacing: 22
                SkinCard { skin: "overclock"; width: (stage.width - 22) / 2; height: 300 }
                SkinCard { skin: "bauhaus"; width: (stage.width - 22) / 2; height: 300 }
            }
            Txt {
                width: stage.width
                wrapMode: Text.Wrap; elide: Text.ElideNone
                color: Theme.inkSoft
                text: "Each skin keeps its own palette and wallpaper, so you can flip back and forth. OVERCLOCK adds the cockpit HUD (Super+H) and Sentinel (Super+X); Bauhaus brings back the clock card and Roo."
            }
        }

        // ── look ────────────────────────────────────────────────────────────
        Column {
            visible: root.section === "look" && Theme.cyber
            width: parent.width
            spacing: 22
            Txt { text: "Neon"; weight: Font.Black; font.pixelSize: Theme.size.xl }
            Row {
                spacing: 18
                Repeater {
                    model: Theme.neonKeys
                    Column {
                        required property string modelData
                        spacing: 8
                        NeonSwatch { key: modelData; width: 300; height: 170 }
                        Txt { width: 300; text: Theme.neons[modelData].note; color: Theme.inkSoft; font.pixelSize: Theme.size.sm; wrapMode: Text.Wrap; elide: Text.ElideNone }
                    }
                }
            }
            Txt { width: stage.width; text: "The neon follows you everywhere: bar, HUD, windows' borders, the terminal, GTK apps, the boot screen and Plevel."; color: Theme.inkSoft; wrapMode: Text.Wrap; elide: Text.ElideNone }
        }
        Column {
            visible: root.section === "look" && !Theme.cyber
            width: parent.width
            spacing: 22
            Txt { text: "Palette"; weight: Font.Black; font.pixelSize: Theme.size.xl }
            Row {
                spacing: 18
                Repeater {
                    model: Theme.paletteKeys
                    Column {
                        required property string modelData
                        spacing: 8
                        PaletteSwatch { key: modelData; width: 230; height: 150 }
                        Txt { width: 230; text: Theme.palettes[modelData].note; color: Theme.inkSoft; font.pixelSize: Theme.size.sm; wrapMode: Text.Wrap; elide: Text.ElideNone }
                    }
                }
            }
            Row {
                spacing: 40
                Column {
                    spacing: 10
                    Txt { text: "Day or night"; weight: Font.Black; font.pixelSize: Theme.size.xl }
                    Row {
                        spacing: 12
                        TButton { text: "Day"; icon: "sun"; active: !Settings.dark; activeColor: Theme.yellow; onClicked: Settings.dark = false }
                        TButton { text: "Night"; icon: "moon"; active: Settings.dark; activeColor: Theme.blue; onClicked: Settings.dark = true }
                    }
                }
                Column {
                    spacing: 10
                    Txt { text: "Highlight colour"; weight: Font.Black; font.pixelSize: Theme.size.xl }
                    Row {
                        spacing: 12
                        Repeater {
                            model: 4
                            Item {
                                required property int index
                                width: 48; height: 48
                                Rectangle { x: 4; y: 4; width: 44; height: 44; radius: 22; color: Theme.shadow; visible: Settings.heroAccent === index }
                                Rectangle {
                                    width: 44; height: 44; radius: 22
                                    color: Theme.accent(index)
                                    border.color: Theme.outline; border.width: Settings.heroAccent === index ? 4 : 2
                                    Glyph { anchors.centerIn: parent; visible: Settings.heroAccent === index; name: "check"; size: 20; color: Theme.onColor(Theme.accent(index)) }
                                }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Settings.heroAccent = index }
                            }
                        }
                    }
                }
            }
        }

        // ── wallpaper ───────────────────────────────────────────────────────
        Column {
            visible: root.section === "wallpaper"
            width: parent.width
            spacing: 18
            Row {
                spacing: 14
                Txt { text: "Living wallpaper"; weight: Font.Black; font.pixelSize: Theme.size.xl; anchors.verticalCenter: parent.verticalCenter }
                TButton { text: "Shuffle"; icon: "shuffle"; tint: Theme.yellow; onClicked: Settings.wallpaperSeed = Math.floor(Math.random() * 100000) }
                Toggle { checked: Settings.wallpaperAnimated; onToggled: c => Settings.wallpaperAnimated = c; anchors.verticalCenter: parent.verticalCenter }
                Txt { text: "Animate"; anchors.verticalCenter: parent.verticalCenter }
            }
            Grid {
                columns: 2
                spacing: 18
                Repeater {
                    model: Theme.cyber ? root.cyberWalls : root.bauhausWalls
                    Item {
                        required property var modelData
                        readonly property bool on: (Theme.cyber ? Settings.wallpaperCyber : Settings.wallpaper) === modelData.key
                        width: (stage.width - 18) / 2
                        height: 230
                        Rectangle { x: 6; y: 6; width: parent.width - 6; height: parent.height - 6; color: Theme.shadow; visible: on && !Theme.cyber }
                        Rectangle {
                            width: parent.width - 6; height: parent.height - 6
                            color: Theme.surface
                            border.color: Theme.cyber ? (on ? Theme.hero : Theme.line) : Theme.outline
                            border.width: Theme.cyber ? (on ? 2 : 1) : on ? Theme.stroke + 2 : 2
                            WallpaperArt {
                                x: 6; y: 6
                                width: parent.width - 12
                                height: parent.height - 52
                                style: modelData.key
                                animated: false
                            }
                            Row {
                                x: 12
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 10
                                spacing: 10
                                Txt { text: modelData.label; weight: Font.Bold }
                                Txt { text: modelData.note; color: Theme.inkSoft; font.pixelSize: Theme.size.sm; anchors.verticalCenter: parent.verticalCenter }
                            }
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: Theme.cyber ? Settings.wallpaperCyber = modelData.key : Settings.wallpaper = modelData.key
                        }
                    }
                }
            }
        }

        // ── motion ──────────────────────────────────────────────────────────
        Column {
            visible: root.section === "motion"
            width: parent.width
            spacing: 24
            Txt { text: "How bouncy should Roamsa be?"; weight: Font.Black; font.pixelSize: Theme.size.xl }
            Row {
                spacing: 18
                Repeater {
                    model: [
                        { key: "calm", label: "Calm", note: "Slower, gentle, no overshoot.\nKind to battery and eyes.", shape: "circle" },
                        { key: "play", label: "Play", note: "The Roamsa default.\nSnappy with a little bounce.", shape: "square" },
                        { key: "crazy", label: "Crazy", note: "Rubber toys everywhere.\nWindows boing. You asked.", shape: "triangle" }
                    ]
                    Item {
                        id: mcard
                        required property var modelData
                        required property int index
                        readonly property bool on: Settings.motion === modelData.key
                        width: (stage.width - 36) / 3
                        height: 290
                        Rectangle { x: 6; y: 6; width: parent.width - 6; height: parent.height - 6; color: Theme.shadow; visible: !Theme.cyber }
                        Rectangle {
                            width: parent.width - 6; height: parent.height - 6
                            color: Theme.cyber ? (on ? Theme.alpha(Theme.hero, 0.12) : Theme.surface) : on ? Theme.accent(mcard.index) : Theme.surface
                            border.color: Theme.cyber ? (on ? Theme.hero : Theme.line) : Theme.outline
                            border.width: Theme.cyber ? (on ? 2 : 1) : Theme.stroke
                            // a demo shape bouncing at this card's speed
                            Item {
                                id: demo
                                width: parent.width; height: 140
                                Geo {
                                    id: ball
                                    kind: Theme.cyber ? ["hex", "diamond", "chevron"][mcard.index] : mcard.modelData.shape
                                    width: 56; height: 56
                                    x: parent.width / 2 - 28
                                    y: 70
                                    fill: Theme.cyber ? (on ? Theme.hero : Theme.alpha(Theme.hero, 0.25)) : on ? Theme.surface : Theme.accent(mcard.index)
                                    stroke: Theme.outline; strokeWidth: Theme.stroke
                                    SequentialAnimation on y {
                                        loops: Animation.Infinite
                                        running: true
                                        NumberAnimation { to: 14; duration: mcard.modelData.key === "calm" ? 900 : mcard.modelData.key === "crazy" ? 260 : 420; easing.type: Easing.OutQuad }
                                        NumberAnimation { to: 70; duration: mcard.modelData.key === "calm" ? 900 : mcard.modelData.key === "crazy" ? 420 : 520; easing.type: mcard.modelData.key === "calm" ? Easing.InOutSine : Easing.OutBounce }
                                        PauseAnimation { duration: 300 }
                                    }
                                }
                            }
                            Column {
                                x: 20
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 20
                                spacing: 6
                                Txt { text: mcard.modelData.label; caps: Theme.cyber; weight: Font.Black; font.pixelSize: Theme.size.xl; color: Theme.cyber ? (on ? Theme.hero : Theme.ink) : on ? Theme.onColor(Theme.accent(mcard.index)) : Theme.ink }
                                Txt { text: mcard.modelData.note; color: Theme.cyber ? Theme.inkSoft : on ? Theme.onColor(Theme.accent(mcard.index)) : Theme.inkSoft; elide: Text.ElideNone }
                            }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Settings.motion = mcard.modelData.key }
                    }
                }
            }
            Row {
                spacing: 40
                Column {
                    spacing: 8
                    Txt { text: "Window gaps · " + Settings.gaps + " px"; weight: Font.Bold }
                    Slider { width: 380; value: Settings.gaps / 32; handle: "square"; fill: Theme.blue; onMoved: v => Settings.gaps = Math.round(v * 32) }
                }
                Column {
                    spacing: 8
                    Txt { text: "Window border · " + Settings.borderSize + " px"; weight: Font.Bold }
                    Slider { width: 380; value: Settings.borderSize / 8; handle: "triangle"; fill: Theme.red; onMoved: v => Settings.borderSize = Math.round(v * 8) }
                }
            }
        }

        // ── desktop ─────────────────────────────────────────────────────────
        Column {
            visible: root.section === "desktop"
            width: parent.width
            spacing: 14
            Txt { text: "Desktop"; weight: Font.Black; font.pixelSize: Theme.size.xl }
            Repeater {
                model: [
                    { label: "OVERCLOCK cockpit HUD on the desktop (Super+H)", key: "showHud" },
                    { label: "Bauhaus clock card on the desktop", key: "showWidgets" },
                    { label: "Show the mascot (Sentinel / Roo)", key: "mascot" },
                    { label: "Hide the dock until I point at it", key: "dockAutohide" },
                    { label: "24-hour clock", key: "clock24" },
                    { label: "Play little UI sounds", key: "sounds" }
                ]
                Rectangle {
                    required property var modelData
                    width: Math.min(760, stage.width)
                    height: 58
                    color: Theme.surface
                    border.color: Theme.cyber ? Theme.line : Theme.outline; border.width: Theme.cyber ? 1 : 2
                    Txt { x: 18; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; font.pixelSize: Theme.size.lg }
                    Toggle {
                        anchors.right: parent.right; anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        checked: Settings[modelData.key]
                        onToggled: c => Settings[modelData.key] = c
                    }
                }
            }
            Row {
                spacing: 14
                Txt { text: "Call me"; font.pixelSize: Theme.size.lg; anchors.verticalCenter: parent.verticalCenter }
                Field {
                    width: 320; height: 50
                    icon: "sparkle"
                    placeholder: "Your name"
                    Component.onCompleted: text = Settings.userName
                    onAccepted: Settings.userName = text.trim() || "Pankaj"
                }
            }
        }

        // ── sentinel ────────────────────────────────────────────────────────
        StudioSentinel {
            visible: root.section === "sentinel"
            stageWidth: stage.width
        }

        // ── about ───────────────────────────────────────────────────────────
        Item {
            visible: root.section === "about"
            anchors.fill: parent
            Row {
                spacing: 40
                Item {
                    visible: Theme.cyber
                    width: 330; height: 330
                    Mascot { anchors.centerIn: parent; s: 300; mood: "happy"; load: Stats.cpu }
                }
                Item {
                    visible: !Theme.cyber
                    width: 330; height: 330
                    Geo { kind: "circle"; width: 220; height: 220; fill: Theme.red; stroke: Theme.outline; strokeWidth: 5 }
                    Geo { kind: "square"; width: 170; height: 170; x: 140; y: 120; fill: Theme.yellow; stroke: Theme.outline; strokeWidth: 5 }
                    Geo { kind: "triangle"; width: 170; height: 150; x: 40; y: 170; fill: Theme.blue; stroke: Theme.outline; strokeWidth: 5 }
                }
                Column {
                    spacing: 10
                    anchors.verticalCenter: parent.verticalCenter
                    Txt { text: Theme.cyber ? "OVERCLOCK" : "ROAMSA"; font.family: Theme.display; font.pixelSize: 72; weight: Font.Bold; font.letterSpacing: Theme.cyber ? 8 : 0; color: Theme.cyber ? Theme.hero : Theme.ink }
                    Txt { text: Theme.cyber ? "ROAMSA 2.0 // OVERCLOCK SKIN // \"" + Theme.n.name.toUpperCase() + "\"" : "Bauhaus Play · version 2.0 \"Dessau\""; weight: Font.Bold; font.pixelSize: Theme.size.lg }
                    Item { width: 1; height: 10 }
                    Txt { text: "Designed & built by"; color: Theme.inkSoft; font.pixelSize: Theme.size.lg }
                    Txt { text: "K S Pankaj"; weight: Font.Black; font.pixelSize: Theme.size.xxl }
                    Txt { text: "github.com/pankqx  ·  linkedin.com/in/pankqx"; color: Theme.cyber ? Theme.hero : Theme.blue; weight: Font.DemiBold }
                    Item { width: 1; height: 14 }
                    Txt { text: "Running on " + (Host.os || "Ubuntu") + " · Hyprland · Quickshell · Qt 6 · kernel " + Host.kernel; color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                    Txt { text: Stats.cpuModel.replace("(R)", "").replace("(TM)", "").replace(/CPU @.*/, "").trim() + "  ·  " + Stats.bytes(Stats.mem.total) + " RAM  ·  " + Stats.gpus.map(g => g.name).join(" + "); color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                }
            }
        }
    }
}
