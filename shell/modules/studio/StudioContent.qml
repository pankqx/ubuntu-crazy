import QtQuick
import qs.config
import qs.components
import qs.services
import qs.modules.wallpaper
import qs.modules.control

// ROAMSA STUDIO — every customisation in one place, applied live.
Rectangle {
    id: root
    color: Theme.bg
    implicitWidth: 1100
    implicitHeight: 780

    property string section: "look"
    readonly property var sections: [
        { key: "look", label: "Look", shape: "circle" },
        { key: "wallpaper", label: "Wallpaper", shape: "square" },
        { key: "motion", label: "Motion", shape: "triangle" },
        { key: "desktop", label: "Desktop", shape: "semicircle" },
        { key: "about", label: "About", shape: "diamond" }
    ]

    // ── header ──────────────────────────────────────────────────────────────
    Rectangle {
        id: head
        width: parent.width
        height: 110
        color: Theme.surface
        border.color: Theme.outline
        border.width: Theme.stroke

        Row {
            x: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 18
            Mascot { s: 70; mood: "happy"; visible: Settings.mascot }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Txt { text: "Studio"; font.family: Theme.display; font.pixelSize: 36 }
                Txt { text: "Make Roamsa yours. Everything changes live."; color: Theme.inkSoft }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 24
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
                    color: on ? Theme.accent(index) : (tabMouse.containsMouse ? Theme.surfaceAlt : Theme.surface)
                    border.color: Theme.outline
                    border.width: on ? Theme.stroke : 2
                    Row {
                        id: tabRow
                        anchors.centerIn: parent
                        spacing: 8
                        Geo { kind: modelData.shape; width: 14; height: 14; fill: on ? Theme.onColor(Theme.accent(index)) : Theme.accent(index); anchors.verticalCenter: parent.verticalCenter }
                        Txt { text: modelData.label; weight: Font.Bold; color: on ? Theme.onColor(Theme.accent(index)) : Theme.ink }
                    }
                    MouseArea { id: tabMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.section = modelData.key }
                }
            }
        }
    }

    Item {
        id: stage
        anchors.top: head.bottom
        anchors.topMargin: 26
        anchors.left: parent.left
        anchors.leftMargin: 32
        anchors.right: parent.right
        anchors.rightMargin: 32
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 26

        // ── look ────────────────────────────────────────────────────────────
        Column {
            visible: root.section === "look"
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
                    model: [
                        { key: "composition", label: "Composition", note: "A tile poster that flips itself" },
                        { key: "orbit", label: "Orbit", note: "Kandinsky's circles, drifting" },
                        { key: "grid", label: "Grid", note: "Ink lines, repainting blocks" },
                        { key: "bloom", label: "Bloom", note: "Calm giant shapes, for focus" }
                    ]
                    Item {
                        required property var modelData
                        readonly property bool on: Settings.wallpaper === modelData.key
                        width: (stage.width - 18) / 2
                        height: 230
                        Rectangle { x: 6; y: 6; width: parent.width - 6; height: parent.height - 6; color: Theme.shadow; visible: on }
                        Rectangle {
                            width: parent.width - 6; height: parent.height - 6
                            color: Theme.surface
                            border.color: Theme.outline
                            border.width: on ? Theme.stroke + 2 : 2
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
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Settings.wallpaper = modelData.key }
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
                        Rectangle { x: 6; y: 6; width: parent.width - 6; height: parent.height - 6; color: Theme.shadow }
                        Rectangle {
                            width: parent.width - 6; height: parent.height - 6
                            color: on ? Theme.accent(mcard.index) : Theme.surface
                            border.color: Theme.outline; border.width: Theme.stroke
                            // a demo shape bouncing at this card's speed
                            Item {
                                id: demo
                                width: parent.width; height: 140
                                Geo {
                                    id: ball
                                    kind: mcard.modelData.shape
                                    width: 56; height: 56
                                    x: parent.width / 2 - 28
                                    y: 70
                                    fill: on ? Theme.surface : Theme.accent(mcard.index)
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
                                Txt { text: mcard.modelData.label; weight: Font.Black; font.pixelSize: Theme.size.xl; color: on ? Theme.onColor(Theme.accent(mcard.index)) : Theme.ink }
                                Txt { text: mcard.modelData.note; color: on ? Theme.onColor(Theme.accent(mcard.index)) : Theme.inkSoft; elide: Text.ElideNone }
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
                    { label: "Show the clock card on the desktop", key: "showWidgets" },
                    { label: "Show Roo the mascot", key: "mascot" },
                    { label: "Hide the dock until I point at it", key: "dockAutohide" },
                    { label: "24-hour clock", key: "clock24" },
                    { label: "Play little UI sounds", key: "sounds" }
                ]
                Rectangle {
                    required property var modelData
                    width: Math.min(760, stage.width)
                    height: 58
                    color: Theme.surface
                    border.color: Theme.outline; border.width: 2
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

        // ── about ───────────────────────────────────────────────────────────
        Item {
            visible: root.section === "about"
            anchors.fill: parent
            Row {
                spacing: 40
                Item {
                    width: 330; height: 330
                    Geo { kind: "circle"; width: 220; height: 220; fill: Theme.red; stroke: Theme.outline; strokeWidth: 5 }
                    Geo { kind: "square"; width: 170; height: 170; x: 140; y: 120; fill: Theme.yellow; stroke: Theme.outline; strokeWidth: 5 }
                    Geo { kind: "triangle"; width: 170; height: 150; x: 40; y: 170; fill: Theme.blue; stroke: Theme.outline; strokeWidth: 5 }
                }
                Column {
                    spacing: 10
                    anchors.verticalCenter: parent.verticalCenter
                    Txt { text: "ROAMSA"; font.family: Theme.display; font.pixelSize: 72 }
                    Txt { text: "Bauhaus Play · version 1.0 \"Dessau\""; weight: Font.Bold; font.pixelSize: Theme.size.lg }
                    Item { width: 1; height: 10 }
                    Txt { text: "Designed & built by"; color: Theme.inkSoft; font.pixelSize: Theme.size.lg }
                    Txt { text: "K S Pankaj"; weight: Font.Black; font.pixelSize: Theme.size.xxl }
                    Txt { text: "github.com/pankqx  ·  linkedin.com/in/pankqx"; color: Theme.blue; weight: Font.DemiBold }
                    Item { width: 1; height: 14 }
                    Txt { text: "Running on Ubuntu 24.04 · Hyprland · Quickshell · Qt 6"; color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                    Txt { text: Stats.cpuModel.replace("(R)", "").replace("(TM)", "").replace(/CPU @.*/, "").trim() + "  ·  " + Stats.bytes(Stats.mem.total) + " RAM  ·  " + Stats.gpus.map(g => g.name).join(" + "); color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                }
            }
        }
    }
}
