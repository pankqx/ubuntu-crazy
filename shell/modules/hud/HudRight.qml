import QtQuick
import qs.config
import qs.components
import qs.services

// Right wing of the OVERCLOCK cockpit: Sentinel's ops feed, GPU, network,
// top processes and storage.
Column {
    id: root
    width: 372
    spacing: Theme.gap
    property real available: 900

    // ── 05 SENTINEL ────────────────────────────────────────────────────────
    HudPanel {
        width: root.width; height: 150
        code: "05"; title: "SENTINEL.OPS"
        note: !Settings.aiEnabled ? "OFFLINE" : Ai.busy ? "THINKING" : Ai.online ? Ai.model.toUpperCase() : "NO BRAIN"
        alert: Ai.opsLevel === "alert"

        Mascot {
            id: core
            s: 92
            y: -4
            mood: Ai.busy ? "thinking" : !Ai.online ? "sleepy" : Ai.opsLevel === "alert" ? "surprised" : "idle"
            load: Stats.cpu
        }
        Column {
            x: 104
            width: parent.width - 104
            spacing: 4
            Row {
                spacing: 8
                Repeater {
                    model: [
                        ["FAST", Ai.online],
                        ["DEEP", Ai.deepOnline]
                    ]
                    Row {
                        required property var modelData
                        spacing: 4
                        Rectangle { width: 6; height: 6; y: 4; color: parent.modelData[1] ? Theme.ok : Theme.inkFaint }
                        Txt { text: parent.modelData[0]; numeric: true; font.pixelSize: 10; color: parent.modelData[1] ? Theme.ink : Theme.inkSoft }
                    }
                }
                Txt { text: Ai.opsTime; numeric: true; font.pixelSize: 10; color: Theme.inkSoft }
            }
            Txt {
                width: parent.width
                height: 78
                text: Settings.aiEnabled ? (Ai.opsLine || "Watching the machine. Nothing to report yet.")
                                         : "AI core is off. Turn it on in Studio › Skin."
                wrapMode: Text.WordWrap
                maximumLineCount: 5
                elide: Text.ElideRight
                verticalAlignment: Text.AlignTop
                font.pixelSize: 12
                color: Ai.opsLevel === "alert" ? Theme.danger : Ai.opsLevel === "warn" ? Theme.warn : Theme.ink
            }
            Txt { text: "SUPER+X  // TALK TO SENTINEL"; numeric: true; font.pixelSize: 9; color: Theme.inkSoft }
        }
    }

    // ── 06 GPU ─────────────────────────────────────────────────────────────
    HudPanel {
        id: gpuPanel
        width: root.width; height: 170
        readonly property var d: Stats.dgpu
        readonly property var i: Stats.igpu
        code: "06"; title: "GPU"
        note: d ? (d.awake ? "DGPU ACTIVE" : "DGPU ASLEEP // D3COLD") : "INTEGRATED"
        alert: d && d.awake && (d.temp ?? 0) > 85

        Row {
            spacing: 12
            Gauge {
                width: 108; height: 108
                value: gpuPanel.d && gpuPanel.d.awake ? (gpuPanel.d.util ?? 0) : 0
                color: Theme.hero
                label: gpuPanel.d ? "DGPU" : "GPU"
                valueText: gpuPanel.d && gpuPanel.d.awake ? Math.round((gpuPanel.d.util ?? 0) * 100) + "%" : "ZZ"
            }
            Column {
                width: 220
                spacing: 4
                Txt { text: gpuPanel.d ? gpuPanel.d.name : (gpuPanel.i ? gpuPanel.i.name : "—"); font.pixelSize: 13; weight: Font.Bold; color: Theme.ink; width: parent.width }
                Repeater {
                    model: gpuPanel.d && gpuPanel.d.awake ? [
                        ["TEMP", Math.round(gpuPanel.d.temp ?? 0) + "°C"],
                        ["POWER", (gpuPanel.d.power ?? 0).toFixed(1) + " W"],
                        ["CLOCK", (gpuPanel.d.clock ?? 0) + " MHz"]
                    ] : [["STATE", "sleeping, saving power"], ["WAKE", "prime-run <app>"]]
                    Row {
                        required property var modelData
                        spacing: 6
                        Txt { text: parent.modelData[0]; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: 46 }
                        Txt { text: parent.modelData[1]; numeric: true; font.pixelSize: 11; color: Theme.ink }
                    }
                }
                Txt { text: "VRAM " + (gpuPanel.d && gpuPanel.d.awake ? Stats.bytes(gpuPanel.d.memUsed) + " / " + Stats.bytes(gpuPanel.d.memTotal) : "--"); numeric: true; font.pixelSize: 10; color: Theme.inkSoft }
                SegBar {
                    width: parent.width; height: 7; segments: 28
                    value: gpuPanel.d && gpuPanel.d.awake && gpuPanel.d.memTotal ? gpuPanel.d.memUsed / gpuPanel.d.memTotal : 0
                    color: Theme.p.c3
                }
                Txt { text: "IGPU " + (gpuPanel.i ? Math.round((gpuPanel.i.util ?? 0) * 100) + "%" : "--"); numeric: true; font.pixelSize: 10; color: Theme.inkSoft }
                SegBar { width: parent.width; height: 7; segments: 28; value: gpuPanel.i ? (gpuPanel.i.util ?? 0) : 0; color: Theme.p.c2 }
            }
        }
    }

    // ── 07 NETWORK ─────────────────────────────────────────────────────────
    HudPanel {
        width: root.width; height: 168
        code: "07"; title: "NET.LINK"
        note: Network.connected ? (Network.kind === "wifi" ? Math.round(Network.strength * 100) + "% SIGNAL" : "WIRED") : "NO LINK"
        alert: !Network.connected

        Column {
            spacing: 6
            Row {
                spacing: 10
                Txt { text: Network.connected ? Network.name : "disconnected"; font.pixelSize: 13; weight: Font.Bold; color: Theme.ink; width: 150 }
                Txt { text: Network.ip || "--"; numeric: true; font.pixelSize: 11; color: Theme.hero; width: 110 }
                Txt { text: Network.iface; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: 70 }
            }
            Graph {
                width: 340; height: 62
                values: Stats.rxHistory
                values2: Stats.txHistory
                color: Theme.hero
                color2: Theme.p.c2
                framed: false
            }
            Row {
                spacing: 18
                Txt { text: "↓ " + Stats.rate(Stats.net.rx); numeric: true; font.pixelSize: 12; weight: Font.Bold; color: Theme.hero }
                Txt { text: "↑ " + Stats.rate(Stats.net.tx); numeric: true; font.pixelSize: 12; weight: Font.Bold; color: Theme.p.c2 }
            }
        }
    }

    // ── 08 TOP.PROCS ───────────────────────────────────────────────────────
    HudPanel {
        id: procs
        width: root.width; height: 176
        visible: root.available > 760
        code: "08"; title: "TOP.PROCS"
        note: "BY CPU"

        Column {
            spacing: 5
            Repeater {
                model: Stats.procs.slice().sort((a, b) => b.cpu - a.cpu).slice(0, 5)
                Row {
                    required property var modelData
                    spacing: 8
                    Txt { text: String(modelData.pid).padStart(6, " "); numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: 44 }
                    Txt { text: modelData.name; numeric: true; font.pixelSize: 11; color: Theme.ink; width: 110 }
                    SegBar { width: 110; height: 8; anchors.verticalCenter: parent.verticalCenter; segments: 16; value: Math.min(1, modelData.cpu * 4) }
                    Txt { text: (modelData.cpu * 100).toFixed(1) + "%"; numeric: true; font.pixelSize: 10; color: Theme.hero; width: 40; horizontalAlignment: Text.AlignRight }
                }
            }
        }
    }

    // ── 09 STORAGE ─────────────────────────────────────────────────────────
    HudPanel {
        id: store
        width: root.width
        height: Math.max(0, root.available - 150 - 170 - 168 - (procs.visible ? 176 + Theme.gap : 0) - 4 * Theme.gap)
        visible: height > 90
        code: "09"; title: "STORAGE"
        note: "R " + Stats.rate(Stats.io.read) + "  W " + Stats.rate(Stats.io.write)

        Column {
            id: diskList
            spacing: 7
            Repeater {
                model: Stats.disks.slice(0, Math.max(1, Math.floor((store.bodyHeight) / 34)))
                Column {
                    required property var modelData
                    spacing: 3
                    Row {
                        spacing: 8
                        Txt { text: modelData.mount; numeric: true; font.pixelSize: 11; color: Theme.ink; width: 190 }
                        Txt { text: Stats.bytes(modelData.used) + " / " + Stats.bytes(modelData.total); numeric: true; font.pixelSize: 10; color: Theme.inkSoft }
                    }
                    SegBar { width: 340; height: 8; segments: 40; value: modelData.pct; color: Theme.p.c3 }
                }
            }
        }
        // disk traffic, when there is room for it
        Graph {
            y: diskList.height + 12
            width: 340
            height: Math.min(90, store.bodyHeight - y)
            visible: height > 36
            values: Stats.ioHistory
            color: Theme.p.c3
            framed: false
        }
    }
}
