pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wi-Fi / ethernet state from NetworkManager (nmcli). `nmcli monitor` tells us
// the moment anything changes, so there's no constant polling.
Singleton {
    id: root

    property bool wifiEnabled: true
    property bool connected: false
    property string kind: "none"          // "wifi" | "ethernet" | "none"
    property string name: ""              // SSID or connection name
    property real strength: 0             // 0..1 (wifi only)
    property var networks: []             // [{ ssid, signal, secure, active }]
    property bool scanning: false
    property string ip: ""                // first global IPv4 address
    property string iface: ""

    function refresh() { status.running = true }
    function toggleWifi() {
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifiEnabled ? "off" : "on"])
        wifiEnabled = !wifiEnabled
    }
    function scan() {
        scanning = true
        lister.command = ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list", "--rescan", "yes"]
        lister.running = true
    }
    function connect(ssid) {
        // opens NetworkManager's own password prompt when needed
        Quickshell.execDetached(["nmcli", "--ask", "device", "wifi", "connect", ssid])
    }
    function openSettings() { Quickshell.execDetached(["sh", "-c", "nm-connection-editor || gnome-control-center wifi"]) }

    Process {
        id: status
        command: ["sh", "-c", "nmcli -t -f WIFI g; nmcli -t -f TYPE,STATE,CONNECTION device; nmcli -t -f IN-USE,SIGNAL,SSID device wifi list --rescan no; ip -4 -o addr show scope global | awk '{print \"@ip:\" $2 \":\" $4}' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                root.wifiEnabled = lines[0] === "enabled"
                let kind = "none", name = "", strength = 0
                let ip = "", iface = ""
                for (const l of lines.slice(1)) {
                    if (l.startsWith("@ip:")) { const q = l.split(":"); iface = q[1]; ip = (q[2] || "").split("/")[0]; continue }
                    const p = l.split(":")
                    if (p[0] === "ethernet" && p[1] === "connected") { kind = "ethernet"; name = p.slice(2).join(":") }
                    else if (p[0] === "wifi" && p[1] === "connected" && kind !== "ethernet") { kind = "wifi"; name = p.slice(2).join(":") }
                    else if (p[0] === "*") strength = parseInt(p[1]) / 100
                }
                root.kind = kind
                root.name = name
                root.strength = strength
                root.ip = ip
                root.iface = iface
                root.connected = kind !== "none"
            }
        }
    }

    Process {
        id: lister
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {}, out = []
                for (const l of text.trim().split("\n")) {
                    const p = l.split(":")
                    if (p.length < 4) continue
                    const ssid = p.slice(3).join(":")
                    if (!ssid || seen[ssid]) continue
                    seen[ssid] = true
                    out.push({ ssid: ssid, signal: parseInt(p[1]) / 100, secure: p[2] !== "" && p[2] !== "--", active: p[0] === "*" })
                }
                out.sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
                root.networks = out
                root.scanning = false
            }
        }
    }

    Process {
        id: monitor
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: debounce.restart() }
        onExited: restartMonitor.start()
    }
    Timer { id: restartMonitor; interval: 5000; onTriggered: monitor.running = true }
    Timer { id: debounce; interval: 400; onTriggered: root.refresh() }
    Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }
}
