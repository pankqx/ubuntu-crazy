import QtQuick
import qs.config
import qs.components
import qs.services

// CPU per core, memory, swap and disk I/O over time.
Item {
    id: root

    StatCard {
        id: cpuCard
        width: parent.width
        height: 300
        title: "Processor · " + Stats.cores.length + " threads"
        icon: "cpu"; tone: Theme.red
        note: Math.round(Stats.cpu * 100) + "%  ·  " + (Stats.freq ? (Stats.freq / 1000).toFixed(2) + " GHz" : "") + (Stats.temps.cpu ? "  ·  " + Math.round(Stats.temps.cpu) + "°C" : "")

        Graph {
            id: big
            width: parent.width * 0.55
            height: parent.height
            values: Stats.cpuHistory
            color: Theme.red
        }
        // every core as a tower of squares
        Grid {
            anchors.left: big.right
            anchors.leftMargin: 18
            width: parent.width - big.width - 18
            height: parent.height
            columns: Math.min(8, Math.max(1, Stats.cores.length))
            rows: Math.ceil(Stats.cores.length / columns)
            spacing: 8
            Repeater {
                model: Stats.cores
                Item {
                    required property var modelData
                    required property int index
                    width: (parent.width - (parent.columns - 1) * 8) / parent.columns
                    height: (parent.height - (parent.rows - 1) * 8) / parent.rows
                    Rectangle {
                        anchors.fill: parent
                        anchors.bottomMargin: 14
                        color: Theme.surfaceSunk
                        border.color: Theme.outline; border.width: 2
                        Column {
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 3
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 2
                            Repeater {
                                model: 8
                                Rectangle {
                                    required property int index
                                    readonly property int level: 7 - index
                                    width: 18; height: 9
                                    visible: modelData * 8 > level
                                    color: level >= 6 ? Theme.red : level >= 4 ? Theme.yellow : Theme.blue
                                }
                            }
                        }
                    }
                    Txt {
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: index
                        numeric: true
                        font.pixelSize: 10
                        color: Theme.inkSoft
                    }
                }
            }
        }
    }

    Row {
        anchors.top: cpuCard.bottom
        anchors.topMargin: 16
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 14
        StatCard {
            width: (parent.width - 14) / 2
            height: parent.height
            title: "Memory"
            icon: "ram"; tone: Theme.blue
            note: Stats.bytes(Stats.mem.used) + " of " + Stats.bytes(Stats.mem.total)
            Column {
                anchors.fill: parent
                spacing: 12
                Graph { width: parent.width; height: parent.height - 70; values: Stats.memHistory; color: Theme.blue }
                Repeater {
                    model: [
                        { label: "In use", v: Stats.mem.pct, c: Theme.blue, t: Stats.bytes(Stats.mem.used) },
                        { label: "Swap", v: Stats.mem.swapPct, c: Theme.yellow, t: Stats.bytes(Stats.mem.swapUsed) }
                    ]
                    Row {
                        required property var modelData
                        spacing: 10
                        Txt { width: 64; text: modelData.label; font.pixelSize: Theme.size.sm; color: Theme.inkSoft }
                        Rectangle {
                            width: root.width / 2 - 230; height: 14
                            color: Theme.surfaceAlt; border.color: Theme.outline; border.width: 2
                            Rectangle { x: 2; y: 2; height: 10; width: (parent.width - 4) * modelData.v; color: modelData.c }
                        }
                        Txt { text: modelData.t; numeric: true; font.pixelSize: Theme.size.sm }
                    }
                }
            }
        }
        StatCard {
            width: (parent.width - 14) / 2
            height: parent.height
            title: "Disk activity"
            icon: "disk"; tone: Theme.fourth
            note: "read " + Stats.rate(Stats.io.read) + "  ·  write " + Stats.rate(Stats.io.write)
            Graph { anchors.fill: parent; values: Stats.ioHistory; color: Theme.fourth; style: "blocks" }
        }
    }
}
