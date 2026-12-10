pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Live system vitals from scripts/pulse.py. The light "stream" runs all the
// time (it feeds the bar); the heavier process list only runs while Roamsa
// Pulse (the task manager) is open.
Singleton {
    id: root

    readonly property int capacity: 60
    property var latest: ({})
    property real cpu: 0
    property var cores: []
    property string cpuModel: ""
    property real freq: 0
    property var mem: ({ total: 1, used: 0, pct: 0, swapTotal: 0, swapUsed: 0, swapPct: 0 })
    property var temps: ({})
    property var gpus: []
    property var disks: []
    property var io: ({ read: 0, write: 0 })
    property var net: ({ rx: 0, tx: 0 })
    property var load: [0, 0, 0]
    property real uptime: 0

    property var cpuHistory: []
    property var memHistory: []
    property var gpuHistory: []
    property var rxHistory: []
    property var txHistory: []
    property var ioHistory: []

    readonly property var dgpu: gpus.find(g => g.vendor === "nvidia") ?? null
    readonly property var igpu: gpus.find(g => g.vendor === "intel" || g.vendor === "amd") ?? null
    readonly property real gpu: dgpu && dgpu.awake ? (dgpu.util ?? 0) : (igpu ? (igpu.util ?? 0) : 0)

    // process list (only while wanted)
    property bool wantProcs: false      // Pulse is open
    property bool hudProcs: false       // the OVERCLOCK desktop HUD shows a top-5
    property var procs: []
    property int procCount: 0

    function push(arr, v) { const a = arr.slice(-(capacity - 1)); a.push(v); return a }
    function netScale(v) { return Math.min(1, Math.log10(1 + v / 1024) / 5) } // 0..~100 MB/s on a log scale

    function kill(pid, force) {
        Quickshell.execDetached(["kill", force ? "-KILL" : "-TERM", String(pid)])
    }

    Process {
        id: stream
        running: true
        command: ["python3", Quickshell.shellDir + "/scripts/pulse.py", "stream"]
        stdout: SplitParser {
            onRead: line => {
                let d
                try { d = JSON.parse(line) } catch (e) { return }
                root.latest = d
                root.cpu = d.cpu
                root.cores = d.cores
                root.cpuModel = d.cpuModel
                root.freq = d.freq || 0
                root.mem = d.mem
                root.temps = d.temps
                if (d.gpus) root.gpus = d.gpus
                root.disks = d.disks
                root.io = d.io
                root.net = d.net
                root.load = d.load
                root.uptime = d.uptime
                root.cpuHistory = root.push(root.cpuHistory, d.cpu)
                root.memHistory = root.push(root.memHistory, d.mem.pct)
                root.gpuHistory = root.push(root.gpuHistory, root.gpu)
                root.rxHistory = root.push(root.rxHistory, root.netScale(d.net.rx))
                root.txHistory = root.push(root.txHistory, root.netScale(d.net.tx))
                root.ioHistory = root.push(root.ioHistory, root.netScale(d.io.read + d.io.write))
            }
        }
        onExited: restart.start()
    }
    Timer { id: restart; interval: 3000; onTriggered: stream.running = true }

    Process {
        id: procStream
        running: root.wantProcs || root.hudProcs
        command: ["python3", Quickshell.shellDir + "/scripts/pulse.py", "procs"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const d = JSON.parse(line)
                    root.procs = d.procs
                    root.procCount = d.count
                } catch (e) {}
            }
        }
    }

    // helpers for display
    function bytes(b) {
        if (b === undefined || b === null) return "–"
        const u = ["B", "KB", "MB", "GB", "TB"]
        let i = 0
        while (b >= 1024 && i < u.length - 1) { b /= 1024; i++ }
        return (b >= 100 || i === 0 ? Math.round(b) : b.toFixed(1)) + " " + u[i]
    }
    function rate(b) { return bytes(b) + "/s" }
    function duration(s) {
        const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60)
        return (d ? d + "d " : "") + (h ? h + "h " : "") + m + "m"
    }
}
