pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Who and what this machine is, read once: hostname, kernel, OS, user.
Singleton {
    id: root
    property string hostname: ""
    property string kernel: ""
    property string os: ""
    property string user: Quickshell.env("USER") ?? ""

    Process {
        running: true
        command: ["sh", "-c", "uname -n; uname -r; . /etc/os-release 2>/dev/null; echo \"$PRETTY_NAME\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n")
                root.hostname = l[0] ?? ""
                root.kernel = (l[1] ?? "").replace(/-generic$/, "")
                root.os = l[2] ?? ""
            }
        }
    }
}
