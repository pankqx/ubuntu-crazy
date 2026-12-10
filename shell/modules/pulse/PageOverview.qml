import QtQuick
import qs.config
import qs.components
import qs.services

Item {
    id: root
    readonly property var rootDisk: Stats.disks.find(d => d.mount === "/") ?? Stats.disks[0] ?? null

    Row {
        id: gauges
        width: parent.width
        spacing: 14
        readonly property real gw: (width - 3 * 14) / 4
        Repeater {
            model: [
                { label: "CPU", value: Stats.cpu, color: Theme.red, marker: "square", sub: (Stats.temps.cpu ? Math.round(Stats.temps.cpu) + "°C · " : "") + (Stats.freq ? (Stats.freq / 1000).toFixed(1) + " GHz" : "") },
                { label: "Memory", value: Stats.mem.pct, color: Theme.blue, marker: "circle", sub: Stats.bytes(Stats.mem.used) + " / " + Stats.bytes(Stats.mem.total) },
                { label: Stats.dgpu && !Stats.dgpu.awake ? "GPU · asleep" : "GPU", value: Stats.gpu, color: Theme.yellow, marker: "triangle", sub: Stats.dgpu ? Stats.dgpu.name + (Stats.dgpu.temp ? " · " + Stats.dgpu.temp + "°C" : "") : (Stats.igpu ? Stats.igpu.name : "") },
                { label: "Disk /", value: root.rootDisk ? root.rootDisk.pct : 0, color: Theme.fourth, marker: "diamond", sub: root.rootDisk ? Stats.bytes(root.rootDisk.total - root.rootDisk.used) + " free" : "" }
            ]
            Island {
                required property var modelData
                width: gauges.gw
                height: 230
                lift: 5
                Gauge {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    width: 176; height: 176
                    value: modelData.value
                    color: modelData.color
                    label: modelData.label
                    marker: modelData.marker
                }
                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 186
                    width: parent.width - 20
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData.sub
                    numeric: true
                    color: Theme.inkSoft
                    font.pixelSize: Theme.size.xs
                }
            }
        }
    }

    Row {
        id: graphs
        anchors.top: gauges.bottom
        anchors.topMargin: 16
        width: parent.width
        spacing: 14
        StatCard {
            width: (parent.width - 14) * 0.6
            height: 200
            title: "CPU + memory, last minute"
            icon: "pulse"; tone: Theme.red
            note: "load " + Stats.load.map(l => l.toFixed(2)).join("  ")
            Graph {
                anchors.fill: parent
                values: Stats.cpuHistory
                values2: Stats.memHistory
                color: Theme.red
                color2: Theme.blue
            }
        }
        StatCard {
            width: (parent.width - 14) * 0.4
            height: 200
            title: "Network"
            icon: "net"; tone: Theme.blue
            note: "↓ " + Stats.rate(Stats.net.rx) + "   ↑ " + Stats.rate(Stats.net.tx)
            Graph {
                anchors.fill: parent
                values: Stats.rxHistory
                values2: Stats.txHistory
                color: Theme.blue
                color2: Theme.red
                style: "blocks"
            }
        }
    }

    Row {
        anchors.top: graphs.bottom
        anchors.topMargin: 16
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 14
        StatCard {
            width: (parent.width - 14) * 0.6
            height: parent.height
            title: "Busiest right now"
            icon: "cpu"; tone: Theme.yellow
            note: Stats.procCount + " processes"
            Column {
                anchors.fill: parent
                spacing: 6
                Repeater {
                    model: Stats.procs.slice(0, 5)
                    Item {
                        required property var modelData
                        required property int index
                        width: parent.width; height: 26
                        Geo { width: 12; height: 12; kind: Theme.shapeFor(index); fill: Theme.accent(index); anchors.verticalCenter: parent.verticalCenter }
                        Txt { x: 22; width: parent.width * 0.4; text: modelData.name; weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
                        Rectangle {
                            x: parent.width * 0.45; width: parent.width * 0.35; height: 12
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.surfaceAlt; border.color: Theme.outline; border.width: 1
                            Rectangle { width: parent.width * Math.min(1, modelData.cpu * 4); height: parent.height; color: Theme.accent(index) }
                        }
                        Txt { anchors.right: parent.right; text: (modelData.cpu * 100).toFixed(1) + "%"; numeric: true; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: Theme.size.sm }
                    }
                }
                Txt { visible: Stats.procs.length === 0; text: "Open the Processes tab to start sampling."; color: Theme.inkSoft }
            }
        }
        StatCard {
            width: (parent.width - 14) * 0.4
            height: parent.height
            title: "This machine"
            icon: "info"; tone: Theme.fourth
            Column {
                anchors.fill: parent
                spacing: 7
                Repeater {
                    model: [
                        ["Processor", Stats.cpuModel.replace("(R)", "").replace("(TM)", "").replace(/CPU @.*/, "").trim()],
                        ["Cores", Stats.cores.length + " threads"],
                        ["Graphics", Stats.gpus.map(g => g.name).join(" + ")],
                        ["Uptime", Stats.duration(Stats.uptime)],
                        ["Swap", Stats.bytes(Stats.mem.swapUsed) + " / " + Stats.bytes(Stats.mem.swapTotal)]
                    ]
                    Row {
                        required property var modelData
                        width: parent.width
                        Txt { width: 92; text: modelData[0]; color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                        Txt { width: parent.width - 92; text: modelData[1]; weight: Font.DemiBold; font.pixelSize: Theme.size.sm }
                    }
                }
            }
        }
    }
}
