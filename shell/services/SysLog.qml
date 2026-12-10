pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// A live tail of the system journal for the OVERCLOCK HUD. Runs only while
// something wants it (active > 0). Each line: { t, ident, msg, prio }.
// Ubuntu's first user is in the "adm" group, which may read the system
// journal; if that is refused we fall back to the user journal.
Singleton {
    id: root

    property int active: 0              // consumers (the HUD sets this)
    property var lines: []
    readonly property int keep: 40
    property bool userOnly: false

    function prioName(p) { return ["EMERG", "ALERT", "CRIT", "ERR", "WARN", "NOTE", "INFO", "DEBUG"][p] ?? "INFO" }

    Process {
        id: tail
        running: root.active > 0
        command: ["journalctl", "-f", "-n", "25", "-o", "json"]
            .concat(root.userOnly ? ["--user"] : [])
            .concat(["--output-fields=PRIORITY,SYSLOG_IDENTIFIER,_COMM,MESSAGE"])
        stdout: SplitParser {
            onRead: line => {
                let d
                try { d = JSON.parse(line) } catch (e) { return }
                let msg = d.MESSAGE
                if (Array.isArray(msg)) msg = String.fromCharCode.apply(null, msg.slice(0, 400))
                if (!msg) return
                const us = parseInt(d.__REALTIME_TIMESTAMP || "0")
                const t = us ? Qt.formatTime(new Date(us / 1000), "hh:mm:ss") : ""
                const out = root.lines.slice(-(root.keep - 1))
                out.push({ t: t, ident: d.SYSLOG_IDENTIFIER || d._COMM || "kernel", msg: String(msg).replace(/\s+/g, " ").slice(0, 200), prio: parseInt(d.PRIORITY ?? "6") })
                root.lines = out
            }
        }
        stderr: SplitParser {
            onRead: line => { if (/permission|not seeing messages/i.test(line) && !root.userOnly) root.userOnly = true }
        }
        onExited: if (root.active > 0) again.start()
    }
    Timer { id: again; interval: 4000; onTriggered: tail.running = root.active > 0 }
}
