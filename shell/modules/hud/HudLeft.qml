import QtQuick
import qs.config
import qs.components
import qs.services

// Left wing of the OVERCLOCK cockpit: time, CPU, memory, live system log.
Column {
    id: root
    width: 372
    spacing: Theme.gap
    property real available: 900          // height the column may use

    // ── 01 SYS.TIME ────────────────────────────────────────────────────────
    HudPanel {
        width: root.width; height: 204
        code: "01"; title: "SYS.TIME"
        note: Host.hostname.toUpperCase()

        Row {
            id: clockRow
            y: 2
            spacing: 2
            Txt {
                text: Time.hh
                font.family: Theme.display; font.pixelSize: 74; weight: Font.Bold
                color: Theme.hero
                style: Text.Raised; styleColor: Theme.alpha(Theme.hero, 0.35)
            }
            Txt {
                text: ":"
                font.family: Theme.display; font.pixelSize: 74; weight: Font.Bold
                color: Theme.hero
                opacity: Time.seconds % 2 ? 0.25 : 1
            }
            Txt {
                text: Time.mm
                font.family: Theme.display; font.pixelSize: 74; weight: Font.Bold
                color: Theme.hero
                style: Text.Raised; styleColor: Theme.alpha(Theme.hero, 0.35)
            }
            Column {
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                leftPadding: 8
                spacing: 2
                Txt { text: String(Time.seconds).padStart(2, "0"); numeric: true; font.pixelSize: 26; weight: Font.Bold; color: Theme.ink }
                Txt { text: Time.ampm.length ? Time.ampm : "SEC"; caps: true; font.pixelSize: 10; color: Theme.inkSoft }
            }
        }
        // 60 second ticks
        Row {
            y: 92
            spacing: 2
            Repeater {
                model: 60
                Rectangle {
                    required property int index
                    width: (340 - 59 * 2) / 60; height: index % 5 === 0 ? 10 : 6
                    anchors.bottom: parent.bottom
                    color: index <= Time.seconds ? Theme.hero : Theme.alpha(Theme.hero, 0.15)
                }
            }
        }
        Txt {
            y: 110
            text: Time.weekday + " // " + Qt.formatDate(Time.now, "dd MMM yyyy")
            caps: true; font.pixelSize: 12; weight: Font.Bold; color: Theme.ink
        }
        Grid {
            y: 132
            columns: 2; columnSpacing: 18; rowSpacing: 3
            Repeater {
                model: [
                    ["OPERATOR", "K S PANKAJ"],
                    ["UPTIME", Stats.duration(Stats.uptime)],
                    ["POWER", Battery.available ? Math.round(Battery.percent * 100) + "% " + (Battery.charging ? "AC" : "BAT") : "AC"],
                    ["KERNEL", Host.kernel]
                ]
                Row {
                    required property var modelData
                    spacing: 6
                    Txt { text: parent.modelData[0]; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: 58 }
                    Txt { text: parent.modelData[1]; numeric: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.ink; width: 96 }
                }
            }
        }
    }

    // ── 02 CPU.CORES ───────────────────────────────────────────────────────
    HudPanel {
        width: root.width; height: 218
        code: "02"; title: "CPU.CORES"
        note: (Stats.freq / 1000).toFixed(2) + " GHZ // " + (Stats.temps.cpu ? Math.round(Stats.temps.cpu) + "°C" : "--")
        alert: (Stats.temps.cpu ?? 0) > 92

        Row {
            id: cores
            height: 74
            spacing: 3
            Repeater {
                model: Stats.cores
                Item {
                    required property var modelData
                    required property int index
                    width: (340 - 3 * (Math.max(1, Stats.cores.length) - 1)) / Math.max(1, Stats.cores.length)
                    height: cores.height
                    Rectangle { anchors.fill: parent; anchors.bottomMargin: 14; color: Theme.alpha(Theme.hero, 0.07) }
                    Rectangle {
                        anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                        width: parent.width
                        height: (parent.height - 14) * Math.max(0.03, modelData)
                        color: modelData > 0.9 ? Theme.danger : modelData > 0.7 ? Theme.warn : Theme.hero
                        Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
                        Rectangle { width: parent.width; height: 2; color: Theme.ink; opacity: 0.8 }
                    }
                    Txt {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: index.toString(16).toUpperCase()
                        numeric: true; font.pixelSize: 9; color: Theme.inkSoft
                    }
                }
            }
        }
        Graph {
            y: 82
            width: 340; height: 54
            values: Stats.cpuHistory
            color: Theme.hero
            framed: false
        }
        Row {
            y: 144
            spacing: 14
            Txt { text: "LOAD " + Stats.load.map(v => v.toFixed(2)).join(" "); numeric: true; font.pixelSize: 11; color: Theme.inkSoft }
            Txt { text: "TOTAL " + Math.round(Stats.cpu * 100) + "%"; numeric: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.hero }
            Txt { text: Stats.procCount ? Stats.procCount + " PROCS" : ""; numeric: true; font.pixelSize: 11; color: Theme.inkSoft }
        }
    }

    // ── 03 MEMORY ──────────────────────────────────────────────────────────
    HudPanel {
        width: root.width; height: 118
        code: "03"; title: "MEMORY"
        note: Math.round(Stats.mem.pct * 100) + "%"
        alert: Stats.mem.pct > 0.92

        Column {
            spacing: 8
            Repeater {
                model: [
                    ["RAM", Stats.mem.pct, Stats.bytes(Stats.mem.used) + " / " + Stats.bytes(Stats.mem.total)],
                    ["SWAP", Stats.mem.swapPct ?? 0, Stats.bytes(Stats.mem.swapUsed) + " / " + Stats.bytes(Stats.mem.swapTotal)]
                ]
                Column {
                    required property var modelData
                    spacing: 3
                    Row {
                        spacing: 8
                        Txt { text: parent.parent.modelData[0]; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: 40 }
                        Txt { text: parent.parent.modelData[2]; numeric: true; font.pixelSize: 10; color: Theme.ink }
                    }
                    SegBar { width: 340; height: 10; value: parent.modelData[1]; segments: 40 }
                }
            }
        }
    }

    // ── 04 SYSLOG ──────────────────────────────────────────────────────────
    HudPanel {
        id: log
        width: root.width
        height: Math.max(0, root.available - 204 - 218 - 118 - 3 * Theme.gap)
        visible: height > 120
        code: "04"; title: "SYSLOG"
        note: "JOURNAL // LIVE"

        Item {
            anchors.fill: parent
            clip: true
            Column {
                anchors.bottom: parent.bottom
                width: parent.width
                spacing: 2
                Repeater {
                    model: SysLog.lines.slice(-Math.floor(log.bodyHeight / 15))
                    Txt {
                        required property var modelData
                        required property int index
                        width: parent.width
                        text: modelData.t + " " + modelData.ident + "  " + modelData.msg
                        numeric: true
                        font.pixelSize: 10
                        color: modelData.prio <= 3 ? Theme.danger : modelData.prio === 4 ? Theme.warn
                             : modelData.ident === "kernel" ? Theme.hero : Theme.alpha(Theme.ink, 0.72)
                        textFormat: Text.PlainText
                    }
                }
                Rectangle {
                    width: 7; height: 12; color: Theme.hero
                    SequentialAnimation on opacity { loops: Animation.Infinite; NumberAnimation { to: 0; duration: 500 } NumberAnimation { to: 1; duration: 500 } }
                }
            }
        }
    }
}
