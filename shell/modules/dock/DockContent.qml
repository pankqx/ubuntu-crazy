import QtQuick
import qs.config
import qs.components
import qs.services

// The dock: apps on geometric tiles. Hover magnifies like a wave of toys
// popping up; running apps get a little triangle; the focused one gets a bar.
Item {
    id: root
    implicitWidth: island.width
    implicitHeight: 104

    property real hoverX: -1000         // mouse x over the row, for the wave
    readonly property int tile: 54

    // pinned apps first, then anything running that isn't pinned
    readonly property var items: {
        const out = []
        const pinnedIds = Apps.pinned.map(e => e.id.toLowerCase())
        for (const e of Apps.pinned) {
            const id = e.id.toLowerCase()
            const run = Compositor.running.find(r => r.appId === id || id.includes(r.appId) || r.appId.includes(id.replace(/\.desktop$/, "")))
            out.push({ entry: e, name: e.name, run: run ?? null, pinned: true })
        }
        for (const r of Compositor.running) {
            if (out.some(o => o.run === r)) continue
            const e = Apps.byId(r.appId)
            out.push({ entry: e, name: e ? e.name : r.appId, run: r, pinned: false })
        }
        return out
    }

    property alias island: island

    Island {
        id: island
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        height: root.tile + 28 + lift
        width: row.implicitWidth + 28 + lift

        Row {
            id: row
            x: 14
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            spacing: 10

            Repeater {
                model: root.items
                Item {
                    id: slot
                    required property var modelData
                    required property int index
                    width: root.tile
                    height: root.tile

                    // magnification: closer to the pointer = bigger + higher
                    readonly property real dist: Math.abs(root.hoverX - (x + width / 2))
                    readonly property real pull: Math.max(0, 1 - dist / 150)
                    readonly property bool running: !!modelData.run
                    readonly property bool focused: running && modelData.run.focused

                    Item {
                        id: lifter
                        width: parent.width; height: parent.height
                        y: -slot.pull * 18
                        scale: 1 + slot.pull * 0.28
                        transformOrigin: Item.Bottom
                        Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.5 } }
                        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.5 } }

                        // OVERCLOCK: a dark cut-corner socket that lights up
                        ChamferRect {
                            visible: Theme.cyber
                            anchors.fill: parent
                            cut: 10
                            brackets: slot.focused
                            scanlines: false
                            glow: slot.pull > 0.5 || slot.focused
                            hot: slot.pull > 0.6 || slot.focused
                            fill: slot.focused ? Theme.alpha(Theme.hero, 0.18) : Theme.alpha(Theme.bg, 0.7)
                            stroke: Theme.alpha(Theme.hero, 0.35)
                        }
                        // the coloured tile behind the icon
                        Geo {
                            visible: !Theme.cyber
                            anchors.fill: parent
                            kind: slot.index % 3 === 1 ? "circle" : "square"
                            fill: slot.focused ? Theme.hero : (slot.pull > 0.6 ? Theme.accent(slot.index) : Theme.surfaceAlt)
                            stroke: Theme.outline
                            strokeWidth: Theme.stroke
                            Behavior on fill { ColorAnimation { duration: Theme.fast } }
                        }
                        AppIcon {
                            anchors.centerIn: parent
                            size: 34
                            entry: slot.modelData.entry
                            fallbackName: slot.modelData.name
                            hue: slot.index + 1
                        }

                        // launch bounce
                        SequentialAnimation {
                            id: bounce
                            NumberAnimation { target: lifter; property: "y"; to: -34; duration: 180; easing.type: Easing.OutQuad }
                            NumberAnimation { target: lifter; property: "y"; to: 0; duration: 520; easing.type: Easing.OutBounce }
                        }
                        function hop() { bounce.restart() }
                    }

                    // running indicator
                    Rectangle {
                        visible: slot.running
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.bottom
                        anchors.topMargin: 5
                        width: slot.focused ? 22 : 7
                        height: Theme.cyber ? 3 : 5
                        color: slot.focused ? Theme.hero : Theme.cyber ? Theme.alpha(Theme.hero, 0.6) : Theme.ink
                        Behavior on width { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
                    }

                    // name tag
                    Rectangle {
                        visible: slot.pull > 0.92
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: -48
                        width: tagText.implicitWidth + 16
                        height: 24
                        color: Theme.cyber ? Theme.bg : Theme.ink
                        border.color: Theme.cyber ? Theme.hero : "transparent"
                        border.width: Theme.cyber ? 1 : 0
                        Txt {
                            id: tagText
                            anchors.centerIn: parent
                            text: Theme.cyber ? slot.modelData.name.toUpperCase() : slot.modelData.name
                            color: Theme.cyber ? Theme.hero : Theme.bg
                            font.pixelSize: Theme.size.sm
                            weight: Font.DemiBold
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: e => {
                            const m = slot.modelData
                            if (e.button === Qt.RightButton) {
                                if (m.entry) Apps.togglePin(m.entry)
                            } else if (e.button === Qt.LeftButton && m.run && m.run.windows.length) {
                                // focus (or cycle) the app's windows
                                const ws = m.run.windows
                                const i = ws.findIndex(w => w.activated)
                                ws[(i + 1) % ws.length].activate()
                            } else if (m.entry) {
                                lifter.hop()
                                Apps.launch(m.entry)
                            }
                        }
                    }
                }
            }

            // divider + launcher button
            Rectangle { width: Theme.cyber ? 1 : 3; height: root.tile; color: Theme.outline }
            Item {
                width: root.tile; height: root.tile
                Geo {
                    visible: Theme.cyber
                    anchors.fill: parent
                    anchors.margins: 2
                    kind: "hex"
                    fill: Panels.isOpen("launcher") ? Theme.hero : Theme.alpha(Theme.hero, 0.1)
                    stroke: Theme.hero
                    strokeWidth: 1.5
                    rotation: Panels.isOpen("launcher") ? 90 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
                }
                Geo {
                    visible: !Theme.cyber
                    anchors.fill: parent
                    kind: "diamond"
                    fill: Panels.isOpen("launcher") ? Theme.red : Theme.yellow
                    stroke: Theme.outline
                    strokeWidth: Theme.stroke
                    rotation: Panels.isOpen("launcher") ? 45 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                }
                Glyph { anchors.centerIn: parent; name: "apps"; size: 24; accent: Theme.cyber ? Theme.p.c2 : Theme.blue; color: Theme.cyber && Panels.isOpen("launcher") ? Theme.bg : Theme.ink }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Panels.toggle("launcher") }
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onPositionChanged: e => root.hoverX = e.x - row.x
            onExited: root.hoverX = -1000
        }
    }
}
