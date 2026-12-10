pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Installed apps (from .desktop files), fuzzy search, launch counting and the
// pinned dock list.
Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values
        .filter(e => !e.noDisplay)
        .slice()
        .sort((a, b) => a.name.localeCompare(b.name))

    // how often you launch each app, so the launcher learns your favourites
    property var counts: ({})

    readonly property var categories: [
        { key: "all",       label: "All",      shape: "circle" },
        { key: "frequent",  label: "Frequent", shape: "diamond" },
        { key: "Development", label: "Code",   shape: "square" },
        { key: "Network",   label: "Web",      shape: "triangle" },
        { key: "AudioVideo", label: "Media",   shape: "semicircle" },
        { key: "Graphics",  label: "Art",      shape: "quarter" },
        { key: "Office",    label: "Office",   shape: "square" },
        { key: "Game",      label: "Play",     shape: "triangle" },
        { key: "System",    label: "System",   shape: "circle" },
        { key: "Utility",   label: "Tools",    shape: "diamond" }
    ]

    function score(entry, q) {
        const name = entry.name.toLowerCase()
        if (!q) return 1
        if (name.startsWith(q)) return 100 - name.length * 0.1
        if (name.includes(q)) return 60
        const extra = ((entry.genericName || "") + " " + (entry.keywords || []).join(" ") + " " + (entry.comment || "")).toLowerCase()
        if (extra.includes(q)) return 30
        // loose subsequence match: "vsc" → "Visual Studio Code"
        let i = 0
        for (const ch of name) if (ch === q[i]) i++
        return i === q.length ? 10 : 0
    }

    function search(query, category) {
        const q = (query || "").trim().toLowerCase()
        let list = root.all
        if (category === "frequent")
            list = list.filter(e => (root.counts[e.id] || 0) > 0)
        else if (category && category !== "all")
            list = list.filter(e => (e.categories || []).includes(category))
        return list
            .map(e => ({ e: e, s: root.score(e, q) + (root.counts[e.id] || 0) * (q ? 0.5 : 2) }))
            .filter(x => x.s > 0)
            .sort((a, b) => b.s - a.s)
            .map(x => x.e)
    }

    function launch(entry) {
        if (!entry) return
        const c = Object.assign({}, root.counts)
        c[entry.id] = (c[entry.id] || 0) + 1
        root.counts = c
        countsFile.setText(JSON.stringify(c))
        entry.execute()
    }

    function byId(id) {
        return DesktopEntries.byId(id) ?? DesktopEntries.heuristicLookup(id)
    }
    readonly property var pinned: Settings.pinnedApps.map(id => byId(id)).filter(e => !!e)
        .filter((e, i, arr) => arr.findIndex(x => x.id === e.id) === i)

    function isPinned(entry) { return Settings.pinnedApps.includes(entry.id) }
    function togglePin(entry) {
        const list = Settings.pinnedApps.slice()
        const i = list.indexOf(entry.id)
        if (i >= 0) list.splice(i, 1); else list.push(entry.id)
        Settings.pinnedApps = list
    }

    function iconFor(entry) {
        return entry ? Quickshell.iconPath(entry.icon, "application-x-executable") : ""
    }

    FileView {
        id: countsFile
        path: Settings.dir + "/launch-counts.json"
        onLoaded: { try { root.counts = JSON.parse(text()) } catch (e) {} }
    }
}
