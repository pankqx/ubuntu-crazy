import QtQuick
import qs.config
import qs.components
import qs.services

// The control centre: drops from the top-right corner of the bar.
Item {
    id: root
    property bool open: true
    signal closeRequested()
    implicitWidth: 470
    implicitHeight: Math.min(980, body.implicitHeight + 40)

    Island {
        id: panel
        anchors.fill: parent
        lift: 7
        transformOrigin: Item.TopRight
        scale: root.open ? 1 : 0.6
        opacity: root.open ? 1 : 0
        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }

        Flickable {
            anchors.fill: parent
            anchors.margins: 18
            anchors.rightMargin: 18 + panel.lift
            anchors.bottomMargin: 18 + panel.lift
            contentHeight: body.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: body
                width: parent.width
                spacing: 16

                // ── header ──────────────────────────────────────────────────
                Row {
                    width: parent.width
                    spacing: 12
                    Mascot { s: 46; mood: Settings.dnd ? "sleepy" : "happy"; visible: Settings.mascot }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 46 - 3 * 46 - 40
                        Txt { text: Settings.userName; weight: Font.Black; font.pixelSize: Theme.size.xl }
                        Txt { text: Time.weekday + ", " + Time.dayMonth; color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                    }
                    CircleButton { diameter: 38; icon: "palette"; onClicked: Panels.show("studio") }
                    CircleButton { diameter: 38; icon: "lock"; onClicked: { root.closeRequested(); Session.lock() } }
                    CircleButton { diameter: 38; icon: "power"; active: true; activeColor: Theme.red; onClicked: Panels.show("power") }
                }

                // ── quick toggles ───────────────────────────────────────────
                Grid {
                    columns: 3
                    spacing: 10
                    readonly property real tw: (body.width - 20) / 3
                    QuickTile {
                        width: parent.tw
                        icon: Network.kind === "ethernet" ? "ethernet" : (Network.wifiEnabled ? "wifi" : "wifi-off")
                        label: Network.kind === "ethernet" ? "Ethernet" : "Wi-Fi"
                        sub: Network.connected ? Network.name : (Network.wifiEnabled ? "Not connected" : "Off")
                        on: Network.wifiEnabled || Network.kind === "ethernet"
                        tone: Theme.blue; shape: "circle"
                        onClicked: Network.toggleWifi()
                        onSecondary: wifiList.shown = !wifiList.shown
                    }
                    QuickTile {
                        width: parent.tw
                        icon: "bluetooth"; label: "Bluetooth"; sub: Bt.summary
                        on: Bt.enabled; tone: Theme.blue; shape: "triangle"
                        onClicked: Bt.toggle()
                        onSecondary: Bt.openSettings()
                    }
                    QuickTile {
                        width: parent.tw
                        icon: Settings.dnd ? "bell-off" : "bell"; label: "Focus"
                        sub: Settings.dnd ? "Do not disturb" : "Notifications on"
                        on: Settings.dnd; tone: Theme.red; shape: "square"
                        onClicked: Settings.dnd = !Settings.dnd
                    }
                    QuickTile {
                        width: parent.tw
                        // OVERCLOCK is always dark, so there this tile flips the skin instead
                        icon: Theme.cyber ? "shapes" : Settings.dark ? "moon" : "sun"
                        label: Theme.cyber ? "Overclock" : Settings.dark ? "Night" : "Day"
                        sub: Theme.cyber ? "Skin · tap for Bauhaus" : "Theme mode"
                        on: Theme.cyber || Settings.dark; tone: Theme.cyber ? Theme.hero : Theme.fourth; shape: "semicircle"
                        onClicked: Theme.cyber ? Settings.skin = "bauhaus" : Settings.dark = !Settings.dark
                        onSecondary: Settings.skin = Theme.cyber ? "bauhaus" : "overclock"
                    }
                    QuickTile {
                        width: parent.tw
                        icon: "mic"; label: "Mic"; sub: Audio.micMuted ? "Muted" : "Listening"
                        on: !Audio.micMuted; tone: Theme.yellow; shape: "quarter"
                        onClicked: Audio.toggleMic()
                    }
                    QuickTile {
                        width: parent.tw
                        icon: "bolt"
                        label: Battery.profile === "performance" ? "Turbo" : Battery.profile === "power-saver" ? "Saver" : "Balanced"
                        sub: "Power mode"
                        on: Battery.profile !== "balanced"
                        tone: Battery.profile === "performance" ? Theme.red : Theme.fourth
                        shape: "diamond"
                        onClicked: {
                            const p = Battery.profiles
                            Battery.setProfile(p[(p.indexOf(Battery.profile) + 1) % p.length])
                        }
                    }
                }

                // ── wifi networks (right-click the Wi-Fi tile) ──────────────
                Column {
                    id: wifiList
                    property bool shown: false
                    visible: shown
                    width: parent.width
                    spacing: 6
                    onShownChanged: if (shown) Network.scan()
                    Txt { text: Network.scanning ? "Looking for networks…" : "Networks"; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.xs; color: Theme.inkSoft }
                    Repeater {
                        model: Network.networks
                        Rectangle {
                            required property var modelData
                            width: wifiList.width; height: 40
                            color: modelData.active ? Theme.alpha(Theme.blue, 0.15) : Theme.surface
                            border.color: Theme.outline; border.width: 2
                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 12; spacing: 10
                                Row { // signal as 4 rising squares
                                    spacing: 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    Repeater { model: 4; Rectangle { required property int index; width: 5; height: 6 + index * 4; anchors.bottom: parent.bottom; color: modelData.signal > index * 0.25 ? Theme.ink : Theme.surfaceAlt } }
                                }
                                Txt { text: modelData.ssid; weight: modelData.active ? Font.Bold : Font.Medium }
                                Glyph { visible: modelData.secure; name: "lock"; size: 14; color: Theme.inkSoft }
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Network.connect(modelData.ssid) }
                        }
                    }
                }

                // ── sliders ─────────────────────────────────────────────────
                Column {
                    width: parent.width
                    spacing: 6
                    Txt { text: "Sound · " + Audio.device; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.xs; color: Theme.inkSoft; width: parent.width }
                    Slider {
                        width: parent.width
                        icon: Audio.muted ? "mute" : "volume"
                        value: Math.min(1, Audio.volume)
                        fill: Theme.red
                        onMoved: v => Audio.setVolume(v)
                    }
                    Item { width: 1; height: 4 }
                    Txt { visible: Brightness.available; text: "Brightness"; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.xs; color: Theme.inkSoft }
                    Slider {
                        visible: Brightness.available
                        width: parent.width
                        icon: "sun"
                        handle: "square"
                        value: Brightness.value
                        fill: Theme.yellow
                        onMoved: v => Brightness.set(v)
                    }
                }

                // ── now playing ─────────────────────────────────────────────
                MediaCard { visible: Media.active; width: parent.width }

                // ── palettes ────────────────────────────────────────────────
                Column {
                    width: parent.width
                    spacing: 8
                    Txt { text: Theme.cyber ? "Neon" : "Palette"; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.xs; color: Theme.inkSoft }
                    Row {
                        visible: !Theme.cyber
                        spacing: 10
                        Repeater {
                            model: Theme.paletteKeys
                            PaletteSwatch { required property string modelData; key: modelData; width: (body.width - 30) / 4 }
                        }
                    }
                    Row {
                        visible: Theme.cyber
                        spacing: 10
                        Repeater {
                            model: Theme.neonKeys
                            Item {
                                id: ns
                                required property string modelData
                                readonly property var pal: Theme.neons[modelData]
                                readonly property bool cur: Theme.neonKey === modelData
                                width: (body.width - 20) / 3; height: 58
                                ChamferRect { anchors.fill: parent; cut: 10; scanlines: false; brackets: ns.cur; hot: ns.cur || nm.containsMouse; glow: ns.cur; accent: ns.pal.c1; fill: ns.pal.bg; stroke: ns.cur ? ns.pal.c1 : Theme.alpha(ns.pal.c1, 0.3) }
                                Row {
                                    x: 12; y: 12; spacing: 4
                                    Repeater { model: [ns.pal.c1, ns.pal.c2, ns.pal.c3]; Rectangle { required property var modelData; width: 18; height: 6; color: modelData } }
                                }
                                Txt { x: 12; y: 28; text: ns.pal.name; caps: true; weight: Font.Bold; font.pixelSize: 13; color: ns.pal.c1 }
                                MouseArea { id: nm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Settings.neon = ns.modelData }
                            }
                        }
                    }
                }

                // ── battery ─────────────────────────────────────────────────
                Row {
                    visible: Battery.available
                    spacing: 10
                    Glyph { name: Battery.charging ? "bolt" : "battery"; size: 20; anchors.verticalCenter: parent.verticalCenter }
                    Txt { text: Math.round(Battery.percent * 100) + "%"; weight: Font.Black; font.pixelSize: Theme.size.lg; numeric: true }
                    Txt { text: Battery.timeLeft; color: Theme.inkSoft; anchors.verticalCenter: parent.verticalCenter }
                }

                // ── notifications ───────────────────────────────────────────
                Row {
                    width: parent.width
                    Txt { text: "Notifications"; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.xs; color: Theme.inkSoft; width: parent.width - clear.width }
                    Txt {
                        id: clear
                        text: Notifs.count > 0 ? "Clear all" : ""
                        font.pixelSize: Theme.size.xs; weight: Font.Bold; color: Theme.red
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.clearAll() }
                    }
                }
                Column {
                    width: parent.width
                    spacing: 8
                    Repeater {
                        model: Notifs.history.slice().reverse().slice(0, 6)
                        NotifCard { required property var modelData; n: modelData; width: body.width; compact: true; onDismissed: Notifs.dismiss(modelData) }
                    }
                    Row {
                        visible: Notifs.count === 0
                        spacing: 12
                        Geo { kind: "circle"; width: 18; height: 18; fill: Theme.fourth; anchors.verticalCenter: parent.verticalCenter }
                        Txt { text: "All caught up."; color: Theme.inkSoft }
                    }
                }
            }
        }
    }
}
