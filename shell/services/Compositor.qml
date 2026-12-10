pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Windows and workspaces. Wraps Hyprland's IPC and the standard Wayland
// toplevel list so the rest of the shell never talks to Hyprland directly.
Singleton {
    id: root

    readonly property int minWorkspaces: 5
    readonly property int focusedId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

    // [{ id, focused, occupied, urgent, windows }] — always at least 5 slots,
    // more if you've opened higher workspaces.
    readonly property var workspaces: {
        const list = Hyprland.workspaces.values.filter(w => w.id > 0)
        let maxId = root.minWorkspaces
        for (const w of list) maxId = Math.max(maxId, w.id)
        const out = []
        for (let i = 1; i <= maxId; i++) {
            const w = list.find(x => x.id === i)
            out.push({
                id: i,
                focused: i === root.focusedId,
                occupied: !!w && w.toplevels.values.length > 0,
                windows: w ? w.toplevels.values.length : 0,
                urgent: !!w && w.urgent
            })
        }
        return out
    }

    readonly property Toplevel active: ToplevelManager.activeToplevel
    readonly property string activeTitle: active ? active.title : ""
    readonly property string activeAppId: active ? active.appId : ""

    // running windows grouped by app id, for the dock
    readonly property var running: {
        const groups = {}
        for (const t of ToplevelManager.toplevels.values) {
            const id = (t.appId || "unknown").toLowerCase()
            if (!groups[id]) groups[id] = { appId: id, windows: [], focused: false }
            groups[id].windows.push(t)
            if (t.activated) groups[id].focused = true
        }
        return Object.values(groups)
    }

    function dispatch(lua, legacy) {
        Hyprland.dispatch(Hyprland.usingLua ? lua : legacy)
    }
    function goTo(id) { dispatch(`hl.dsp.focus({ workspace = ${id} })`, `workspace ${id}`) }
    function next() { dispatch(`hl.dsp.focus({ workspace = "e+1" })`, "workspace e+1") }
    function prev() { dispatch(`hl.dsp.focus({ workspace = "e-1" })`, "workspace e-1") }
    function exit() { dispatch("hl.dsp.exit()", "exit") }
    function setAnimationSpeed(level) {
        // Hyprland itself follows the Studio motion setting too
        Quickshell.execDetached(["sh", "-c", `${Quickshell.shellDir}/scripts/motion.sh ${level}`])
    }
}
