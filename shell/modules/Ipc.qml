import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

// Commands Hyprland's keyboard shortcuts call, e.g.
//   qs -c roamsa ipc call roamsa launcher
// Try them yourself:  qs -c roamsa ipc show
IpcHandler {
    target: "roamsa"

    function launcher(): void { Panels.toggle("launcher") }
    function control(): void { Panels.toggle("control") }
    function power(): void { Panels.toggle("power") }
    function pulse(): void { Panels.toggle("pulse") }
    function studio(): void { Panels.toggle("studio") }
    function sentinel(): void { Panels.toggle("sentinel") }
    function files(path: string): void { Panels.files = true; if (path) Panels.filesPath = path }
    function ask(question: string): void { Panels.show("sentinel"); Ai.send(question) }
    function explain(subject: string): void { Ai.explain(subject) }
    function summarize(path: string): void { Ai.summarize(path) }
    function craft(request: string): void { Ai.craftCommand(request) }
    function skin(name: string): void { if (name === "overclock" || name === "bauhaus") Settings.skin = name }
    function neon(name: string): void { if (Theme.neons[name]) Settings.neon = name }
    function hud(): void { Settings.showHud = !Settings.showHud }
    function close(): void { Panels.close() }
    function lock(): void { Session.lock() }
    function volume(step: real): void { Audio.step(step) }
    function mute(): void { Audio.toggleMute() }
    function mic(): void { Audio.toggleMic() }
    function brightness(step: real): void { Brightness.step(step) }
    function media(action: string): void {
        if (action === "next") Media.next()
        else if (action === "previous") Media.previous()
        else Media.toggle()
    }
    function shuffle(): void { Settings.wallpaperSeed = Math.floor(Math.random() * 100000) }
    function wallpaper(style: string): void {
        if (["hexradar", "circuit", "datarain", "reactor"].includes(style)) Settings.wallpaperCyber = style
        else Settings.wallpaper = style
    }
    function dark(): void { Settings.dark = !Settings.dark }
    function palette(name: string): void { if (Theme.palettes[name]) Settings.palette = name }
    function motion(level: string): void { Settings.motion = level }
    function dnd(): void { Settings.dnd = !Settings.dnd }
}
