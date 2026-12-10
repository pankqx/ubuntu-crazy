//@ pragma UseQApplication
//@ pragma AppId roamsa
// ╭──────────────────────────────────────────────────────────────────────────╮
// │  ROAMSA desktop shell — OVERCLOCK (neon) and Bauhaus Play skins          │
// │  designed & built by K S Pankaj · github.com/pankqx/ubuntu-crazy         │
// ╰──────────────────────────────────────────────────────────────────────────╯
import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.modules
import qs.modules.wallpaper
import qs.modules.widgets
import qs.modules.bar
import qs.modules.dock
import qs.modules.launcher
import qs.modules.control
import qs.modules.notifications
import qs.modules.osd
import qs.modules.power
import qs.modules.lock
import qs.modules.pulse
import qs.modules.studio
import qs.modules.hud
import qs.modules.sentinel
import qs.modules.files

ShellRoot {
    Wallpaper {}
    DesktopWidgets {}
    Hud {}
    Bar {}
    Dock {}
    Notifications {}
    Osd {}
    Launcher {}
    ControlCenter {}
    PowerMenu {}
    Lock {}
    Pulse {}
    Studio {}
    SentinelConsole {}
    Files {}
    Ipc {}

    // wake the services that must run from the start
    Component.onCompleted: {
        HyprSync.lastDark       // Hyprland / kitty / GTK colour sync
        Notifs.count            // become the notification daemon
        Stats.cpu               // start the vitals stream for the bar
        Sounds.lastOpen         // little UI sounds
        Ai.enabled              // Sentinel: brain status, ops feed, briefing
    }
}
