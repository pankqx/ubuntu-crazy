pragma Singleton
import QtQuick
QtObject {
    property int active: 0
    function prioName(p) { return ["EMERG", "ALERT", "CRIT", "ERR", "WARN", "NOTE", "INFO", "DEBUG"][p] ?? "INFO" }
    property var lines: [
        { t: "10:17:02", ident: "NetworkManager", msg: "<info> device (wlp0s20f3): supplicant interface state: completed", prio: 6 },
        { t: "10:17:09", ident: "kernel", msg: "nvidia 0000:01:00.0: runtime PM: entering D3cold", prio: 6 },
        { t: "10:17:21", ident: "systemd", msg: "Started snap.firefox.firefox-5f3e.scope.", prio: 6 },
        { t: "10:17:40", ident: "pipewire", msg: "spa.alsa: hw:0: snd_pcm_avail after recover: Broken pipe", prio: 4 },
        { t: "10:17:58", ident: "gnome-keyring", msg: "unlocked login keyring", prio: 5 },
        { t: "10:18:03", ident: "sudo", msg: "pank : TTY=pts/1 ; PWD=/home/pank ; USER=root ; COMMAND=/usr/bin/apt update", prio: 5 },
        { t: "10:18:11", ident: "kernel", msg: "thermal thermal_zone7: critical temperature reached? no — 61C ok", prio: 6 },
        { t: "10:18:12", ident: "ollama", msg: "llama runner started in 1.84 seconds", prio: 6 },
        { t: "10:18:16", ident: "bluetoothd", msg: "Failed to set mode: Failed (0x03)", prio: 3 },
        { t: "10:18:20", ident: "quickshell", msg: "OVERCLOCK HUD online", prio: 6 }
    ]
}
