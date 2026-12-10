//@ pragma UseQApplication
//@ pragma AppId roamsa
// ╭──────────────────────────────────────────────────────────────────────────╮
// │  ■ ● ▲  ROAMSA — Bauhaus Play desktop shell                              │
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

ShellRoot {
    Wallpaper {}
    DesktopWidgets {}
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
    Ipc {}

    // wake the services that must run from the start
    Component.onCompleted: {
        HyprSync.lastDark       // Hyprland / kitty / GTK colour sync
        Notifs.count            // become the notification daemon
        Stats.cpu               // start the vitals stream for the bar
        Sounds.lastOpen         // little UI sounds
    }
}
