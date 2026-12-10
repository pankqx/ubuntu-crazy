import QtQuick
import qs.config
import qs.components
import qs.services

// GPUs and storage. The NVIDIA card on an Optimus laptop sleeps when nothing
// uses it — Pulse shows that instead of waking it up to ask.
Item {
    id: root

    Row {
        id: gpuRow
        width: parent.width
        height: 300
        spacing: 14

        Repeater {
            model: Stats.gpus.length ? Stats.gpus : [{ vendor: "none", name: "No GPU found", awake: false }]
            StatCard {
                id: card
                required property var modelData
                required property int index
                readonly property bool nvidia: modelData.vendor === "nvidia"
                readonly property bool asleep: nvidia && !modelData.awake
                width: (gpuRow.width - (Math.max(1, Stats.gpus.length) - 1) * 14) / Math.max(1, Stats.gpus.length)
                height: gpuRow.height
                title: modelData.name
                icon: "gpu"
                tone: nvidia ? Theme.fourth : Theme.blue
                note: nvidia ? (asleep ? "sleeping · saving battery" : (modelData.power ? modelData.power.toFixed(1) + " W" : "")) : "integrated"

                Row {
                    visible: !card.asleep
                    anchors.fill: parent
                    spacing: 16
                    Gauge {
                        width: 170; height: 170
                        anchors.verticalCenter: parent.verticalCenter
                        value: card.modelData.util ?? 0
                        label: "Load"
                        color: card.nvidia ? Theme.fourth : Theme.blue
                        marker: card.nvidia ? "triangle" : "circle"
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        width: parent.width - 186
                        Repeater {
                            model: [
                                ["Clock", card.modelData.clock ? card.modelData.clock + " MHz" : "–"],
                                ["Temp", card.modelData.temp ? card.modelData.temp + "°C" : "–"],
                                ["Video memory", card.modelData.memTotal ? Stats.bytes(card.modelData.memUsed) + " / " + Stats.bytes(card.modelData.memTotal) : "shared"]
                            ]
                            Column {
                                required property var modelData
                                Txt { text: modelData[0]; caps: true; font.pixelSize: Theme.size.xs; color: Theme.inkSoft; weight: Font.Bold }
                                Txt { text: modelData[1]; numeric: true; weight: Font.Bold; font.pixelSize: Theme.size.lg }
                            }
                        }
                        Rectangle {
                            visible: !!card.modelData.memTotal
                            width: parent.width; height: 14
                            color: Theme.surfaceAlt; border.color: Theme.outline; border.width: 2
                            Rectangle { x: 2; y: 2; height: 10; width: (parent.width - 4) * ((card.modelData.memUsed || 0) / (card.modelData.memTotal || 1)); color: Theme.fourth }
                        }
                    }
                }
                Row {
                    visible: card.asleep
                    anchors.centerIn: parent
                    spacing: 20
                    Mascot { s: 96; mood: "sleepy" }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Txt { text: "Shh — it's sleeping."; weight: Font.Bold; font.pixelSize: Theme.size.lg }
                        Txt { text: "The GTX wakes up when a game or\nheavy app needs it. Until then\nyour battery thanks you."; color: Theme.inkSoft; font.pixelSize: Theme.size.sm; elide: Text.ElideNone }
                    }
                }
            }
        }
    }

    StatCard {
        anchors.top: gpuRow.bottom
        anchors.topMargin: 16
        anchors.bottom: parent.bottom
        width: parent.width
        title: "Storage"
        icon: "disk"; tone: Theme.yellow
        note: "read " + Stats.rate(Stats.io.read) + "  ·  write " + Stats.rate(Stats.io.write)
        Column {
            anchors.fill: parent
            spacing: 16
            Repeater {
                model: Stats.disks
                Item {
                    required property var modelData
                    required property int index
                    width: parent.width
                    height: 54
                    Geo { width: 34; height: 34; kind: index === 0 ? "circle" : "square"; fill: Theme.accent(index + 1); stroke: Theme.outline; strokeWidth: 2; anchors.verticalCenter: parent.verticalCenter }
                    Column {
                        x: 48
                        width: parent.width - 48
                        spacing: 6
                        Row {
                            width: parent.width
                            Txt { text: modelData.mount === "/" ? "System ( / )" : modelData.mount.split("/").pop() || modelData.mount; weight: Font.Bold; width: parent.width * 0.5 }
                            Txt { text: Stats.bytes(modelData.total - modelData.used) + " free of " + Stats.bytes(modelData.total) + "  ·  " + modelData.fs; numeric: true; color: Theme.inkSoft; font.pixelSize: Theme.size.sm; horizontalAlignment: Text.AlignRight; width: parent.width * 0.5 }
                        }
                        Rectangle {
                            width: parent.width; height: 18
                            color: Theme.surfaceAlt; border.color: Theme.outline; border.width: 2
                            Rectangle {
                                x: 3; y: 3; height: 12
                                width: (parent.width - 6) * modelData.pct
                                color: modelData.pct > 0.9 ? Theme.red : Theme.accent(index + 1)
                            }
                            // 10% ruler ticks
                            Repeater { model: 9; Rectangle { required property int index; x: (index + 1) * parent.width / 10; y: 3; width: 1; height: 5; color: Theme.outline; opacity: 0.5 } }
                        }
                    }
                }
            }
        }
    }
}
