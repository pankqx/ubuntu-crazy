pragma Singleton
import QtQuick
// Sample vitals shaped like a Dell G15 5510 (i7-10870H, GTX 1650, 16 GB).
QtObject {
    id: root
    property int capacity: 60
    function wave(n, base, amp, f, seed) { const a = []; for (let i = 0; i < n; i++) a.push(Math.max(0, Math.min(1, base + amp * Math.sin(i / f + seed) + amp * 0.5 * Math.sin(i * 1.7 + seed)))) ; return a }
    property real cpu: 0.37
    property var cores: [0.62, 0.18, 0.44, 0.09, 0.71, 0.25, 0.33, 0.12, 0.55, 0.21, 0.38, 0.06, 0.48, 0.15, 0.29, 0.81]
    property string cpuModel: "Intel(R) Core(TM) i7-10870H CPU @ 2.20GHz"
    property real freq: 3640
    property var mem: ({ total: 16.7e9, used: 9.4e9, pct: 0.56, cached: 3.1e9, swapTotal: 4.29e9, swapUsed: 0.61e9, swapPct: 0.14 })
    property var temps: ({ cpu: 61, nvme: 44 })
    property var gpus: [
        { vendor: "intel", name: "Intel UHD Graphics", awake: true, util: 0.23, clock: 450 },
        { vendor: "nvidia", name: "GTX 1650", awake: true, util: 0.41, memUsed: 1.3e9, memTotal: 4.29e9, temp: 58, power: 21.4, clock: 1395 }
    ]
    property var disks: [
        { dev: "/dev/nvme0n1p2", mount: "/", fs: "ext4", total: 982e9, used: 611e9, pct: 0.62 },
        { dev: "/dev/sda1", mount: "/media/pank/Backup", fs: "ntfs3", total: 1000e9, used: 402e9, pct: 0.40 }
    ]
    property var io: ({ read: 4.2e6, write: 1.1e6 })
    property var net: ({ rx: 2.4e6, tx: 310e3 })
    property var load: [1.42, 1.18, 0.97]
    property real uptime: 18240
    property var dgpu: gpus[1]
    property var igpu: gpus[0]
    property real gpu: 0.41
    property var cpuHistory: wave(60, 0.35, 0.18, 4, 0)
    property var memHistory: wave(60, 0.55, 0.03, 9, 1)
    property var gpuHistory: wave(60, 0.4, 0.2, 6, 2)
    property var rxHistory: wave(60, 0.45, 0.2, 3, 3)
    property var txHistory: wave(60, 0.2, 0.1, 5, 4)
    property var ioHistory: wave(60, 0.3, 0.2, 2, 5)
    property bool wantProcs: false
    property bool hudProcs: false
    property int procCount: 287
    property var procs: [
        { pid: 4121, name: "code", user: "pank", mine: true, cpu: 0.124, mem: 0.061, rss: 1.02e9, threads: 38, state: "S", cmd: "/usr/share/code/code --type=renderer" },
        { pid: 2210, name: "firefox", user: "pank", mine: true, cpu: 0.087, mem: 0.094, rss: 1.57e9, threads: 112, state: "S", cmd: "/snap/firefox/firefox" },
        { pid: 1840, name: "Hyprland", user: "pank", mine: true, cpu: 0.041, mem: 0.012, rss: 0.2e9, threads: 14, state: "S", cmd: "Hyprland" },
        { pid: 1902, name: "quickshell", user: "pank", mine: true, cpu: 0.032, mem: 0.019, rss: 0.31e9, threads: 22, state: "S", cmd: "qs -c roamsa" },
        { pid: 5560, name: "spotify", user: "pank", mine: true, cpu: 0.021, mem: 0.025, rss: 0.42e9, threads: 41, state: "S", cmd: "spotify" },
        { pid: 901, name: "pipewire", user: "pank", mine: true, cpu: 0.012, mem: 0.002, rss: 0.03e9, threads: 3, state: "S", cmd: "/usr/bin/pipewire" },
        { pid: 7781, name: "python3", user: "pank", mine: true, cpu: 0.009, mem: 0.004, rss: 0.06e9, threads: 1, state: "R", cmd: "python3 pulse.py stream" },
        { pid: 412, name: "systemd-journal", user: "root", mine: false, cpu: 0.004, mem: 0.003, rss: 0.05e9, threads: 1, state: "S", cmd: "/usr/lib/systemd/systemd-journald" },
        { pid: 1, name: "systemd", user: "root", mine: false, cpu: 0.001, mem: 0.001, rss: 0.014e9, threads: 1, state: "S", cmd: "/sbin/init splash" },
        { pid: 3381, name: "kitty", user: "pank", mine: true, cpu: 0.001, mem: 0.006, rss: 0.1e9, threads: 9, state: "S", cmd: "kitty" },
        { pid: 2671, name: "NetworkManager", user: "root", mine: false, cpu: 0.0, mem: 0.001, rss: 0.02e9, threads: 4, state: "S", cmd: "/usr/sbin/NetworkManager --no-daemon" }
    ]
    function kill(pid, force) {}
    function bytes(b) {
        if (b === undefined || b === null) return "–"
        const u = ["B", "KB", "MB", "GB", "TB"]; let i = 0
        while (b >= 1024 && i < u.length - 1) { b /= 1024; i++ }
        return (b >= 100 || i === 0 ? Math.round(b) : b.toFixed(1)) + " " + u[i]
    }
    function rate(b) { return bytes(b) + "/s" }
    function duration(s) { const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60); return (d ? d + "d " : "") + (h ? h + "h " : "") + m + "m" }
}
