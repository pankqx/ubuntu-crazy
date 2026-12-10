import QtQuick
import qs.config
import qs.components
import qs.services

// ROAMSA PULSE — the task manager. Ctrl+Shift+Esc from anywhere.
Rectangle {
    id: root
    color: Theme.bg
    implicitWidth: 1240
    implicitHeight: 800

    property string page: "overview"
    readonly property var pages: [
        { key: "overview", label: "Overview", icon: "pulse", shape: "circle" },
        { key: "processes", label: "Processes", icon: "cpu", shape: "square" },
        { key: "performance", label: "Performance", icon: "ram", shape: "triangle" },
        { key: "hardware", label: "GPU & Disks", icon: "gpu", shape: "semicircle" }
    ]

    readonly property string mood: Stats.cpu > 0.85 ? "busy" : Stats.cpu > 0.5 ? "surprised" : Stats.cpu < 0.08 ? "sleepy" : "happy"

    // ── sidebar ─────────────────────────────────────────────────────────────
    Rectangle {
        id: side
        width: 232
        height: parent.height
        color: Theme.surface
        border.color: Theme.cyber ? Theme.line : Theme.outline
        border.width: Theme.cyber ? 1 : Theme.stroke

        Column {
            x: 20; y: 22
            width: parent.width - 40
            spacing: 4
            Row {
                spacing: 4
                Repeater {
                    model: Theme.cyber ? ["hex", "hex", "hex"] : ["square", "circle", "triangle"]
                    Geo { required property string modelData; required property int index; kind: modelData; width: 14; height: Theme.cyber ? 12 : 14; fill: Theme.cyber ? Theme.alpha(Theme.hero, 1 - index * 0.3) : Theme.accent(index) }
                }
            }
            Txt { text: Theme.cyber ? "PULSE" : "Pulse"; font.family: Theme.display; font.pixelSize: 34; weight: Font.Bold; font.letterSpacing: Theme.cyber ? 5 : 0; color: Theme.cyber ? Theme.hero : Theme.ink }
            Txt { text: Theme.cyber ? "SYSTEM MONITOR // LIVE" : "Roamsa task manager"; color: Theme.inkSoft; numeric: Theme.cyber; font.pixelSize: Theme.cyber ? 11 : Theme.size.sm }
        }

        Column {
            y: 140
            width: parent.width
            spacing: 6
            Repeater {
                model: root.pages
                Item {
                    id: nav
                    required property var modelData
                    required property int index
                    readonly property bool on: root.page === modelData.key
                    width: side.width; height: 50
                    Rectangle {
                        x: 12; width: parent.width - 24; height: parent.height
                        color: Theme.cyber ? (nav.on ? Theme.alpha(Theme.hero, 0.14) : navMouse.containsMouse ? Theme.alpha(Theme.hero, 0.05) : "transparent")
                                           : nav.on ? Theme.accent(nav.index) : (navMouse.containsMouse ? Theme.surfaceAlt : "transparent")
                        border.color: Theme.cyber ? (nav.on ? Theme.alpha(Theme.hero, 0.5) : "transparent") : nav.on ? Theme.outline : "transparent"
                        border.width: Theme.cyber ? 1 : Theme.stroke
                        // OVERCLOCK: a lit edge on the active page
                        Rectangle { visible: Theme.cyber && nav.on; width: 3; height: parent.height; color: Theme.hero }
                        Behavior on color { ColorAnimation { duration: Theme.fast } }
                        Row {
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 12
                            Txt { visible: Theme.cyber; text: String(nav.index + 1).padStart(2, "0"); numeric: true; font.pixelSize: 11; color: nav.on ? Theme.hero : Theme.inkFaint; anchors.verticalCenter: parent.verticalCenter }
                            Geo {
                                visible: !Theme.cyber
                                kind: nav.modelData.shape
                                width: 16; height: 16
                                fill: nav.on ? Theme.onColor(Theme.accent(nav.index)) : Theme.accent(nav.index)
                                anchors.verticalCenter: parent.verticalCenter
                                rotation: nav.on ? 0 : -90
                                Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                            }
                            Txt { text: nav.modelData.label; caps: Theme.cyber; weight: nav.on ? Font.Bold : Font.Medium; color: Theme.cyber ? (nav.on ? Theme.hero : Theme.ink) : nav.on ? Theme.onColor(Theme.accent(nav.index)) : Theme.ink }
                        }
                    }
                    MouseArea { id: navMouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.page = nav.modelData.key }
                }
            }
        }

        // Roo reacts to the load
        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 22
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Mascot { anchors.horizontalCenter: parent.horizontalCenter; s: 84; mood: root.mood; visible: Settings.mascot }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.mood === "busy" ? "Working SO hard!" : root.mood === "surprised" ? "Getting busy…" : root.mood === "sleepy" ? "All quiet." : "Running smooth."
                weight: Font.Bold
                font.pixelSize: Theme.size.sm
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "CPU " + Math.round(Stats.cpu * 100) + "% · RAM " + Math.round(Stats.mem.pct * 100) + "%"
                numeric: true
                color: Theme.inkSoft
                font.pixelSize: Theme.size.xs
            }
        }
    }

    // ── pages ───────────────────────────────────────────────────────────────
    Item {
        id: stage
        anchors.left: side.right
        anchors.leftMargin: 24
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.top: parent.top
        anchors.topMargin: 24
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24

        Txt {
            id: heading
            text: root.pages.find(p => p.key === root.page).label
            weight: Font.Black
            font.pixelSize: Theme.size.xxl
        }
        Txt {
            anchors.right: parent.right
            anchors.baseline: heading.baseline
            text: Time.hhmm + "  ·  up " + Stats.duration(Stats.uptime)
            numeric: true
            color: Theme.inkSoft
            font.pixelSize: Theme.size.sm
        }

        Loader {
            id: pageLoader
            anchors.top: heading.bottom
            anchors.topMargin: 18
            anchors.bottom: parent.bottom
            width: parent.width
            sourceComponent: root.page === "processes" ? pProcs : root.page === "performance" ? pPerf : root.page === "hardware" ? pHw : pOverview
            onLoaded: { item.opacity = 0; item.y = 20; enter.restart() }
            ParallelAnimation {
                id: enter
                NumberAnimation { target: pageLoader.item; property: "opacity"; to: 1; duration: Theme.fast }
                NumberAnimation { target: pageLoader.item; property: "y"; to: 0; duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce }
            }
        }
        Component { id: pOverview; PageOverview {} }
        Component { id: pProcs; PageProcesses {} }
        Component { id: pPerf; PagePerformance {} }
        Component { id: pHw; PageHardware {} }
    }
}
