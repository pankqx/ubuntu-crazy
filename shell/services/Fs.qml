pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// File operations for Roamsa Files. Everything goes through `gio` (the same
// GLib layer Nautilus uses), so Trash works, and nothing is ever deleted
// outright. Failures come back as notifications.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") ?? "/"
    readonly property string trashDir: home + "/.local/share/Trash/files"
    property var bookmarks: []          // [{ label, path }] from GTK bookmarks
    property var clip: null             // { paths: [...], cut: bool }
    property int busy: 0
    signal finished(string what, bool ok)

    // the XDG folders, resolved once from user-dirs.dirs
    property var xdg: ({})
    readonly property var places: [
        { label: "Home", path: home, icon: "home" },
        { label: "Desktop", path: xdg.DESKTOP || home + "/Desktop", icon: "desktop" },
        { label: "Documents", path: xdg.DOCUMENTS || home + "/Documents", icon: "notes" },
        { label: "Downloads", path: xdg.DOWNLOAD || home + "/Downloads", icon: "download" },
        { label: "Pictures", path: xdg.PICTURES || home + "/Pictures", icon: "camera" },
        { label: "Music", path: xdg.MUSIC || home + "/Music", icon: "volume" },
        { label: "Videos", path: xdg.VIDEOS || home + "/Videos", icon: "play" },
        { label: "Trash", path: trashDir, icon: "trash" }
    ]

    FileView {
        path: root.home + "/.config/user-dirs.dirs"
        onLoaded: {
            const out = {}
            for (const l of text().split("\n")) {
                const m = l.match(/^XDG_(\w+)_DIR="(.*)"$/)
                if (m) out[m[1]] = m[2].replace("$HOME", root.home)
            }
            root.xdg = out
        }
    }
    FileView {
        path: root.home + "/.config/gtk-3.0/bookmarks"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.bookmarks = text().split("\n").filter(l => l.startsWith("file://")).map(l => {
                const sp = l.indexOf(" ")
                const uri = sp > 0 ? l.slice(0, sp) : l
                const path = decodeURIComponent(uri.slice(7))
                return { path: path, label: sp > 0 ? l.slice(sp + 1) : path.split("/").pop() }
            })
        }
    }

    // ── naming ─────────────────────────────────────────────────────────────
    function join(dir, name) { return (dir.endsWith("/") ? dir : dir + "/") + name }
    function baseName(p) { return p.replace(/\/+$/, "").split("/").pop() || "/" }
    function parent(p) {
        if (p === "/" || p === "") return "/"
        const s = p.replace(/\/+$/, "")
        const i = s.lastIndexOf("/")
        return i <= 0 ? "/" : s.slice(0, i)
    }
    function pretty(p) { return p === home ? "~" : p.startsWith(home + "/") ? "~" + p.slice(home.length) : p }
    // "photo.jpg" → "photo (copy).jpg", "photo (copy 2).jpg"… avoiding `taken`
    function freeName(name, taken) {
        if (!taken.includes(name)) return name
        const dot = name.lastIndexOf(".")
        const stem = dot > 0 ? name.slice(0, dot) : name
        const ext = dot > 0 ? name.slice(dot) : ""
        for (let i = 1; i < 1000; i++) {
            const n = stem + (i === 1 ? " (copy)" : ` (copy ${i})`) + ext
            if (!taken.includes(n)) return n
        }
        return stem + " " + Date.now() + ext
    }

    // ── what a file looks like ─────────────────────────────────────────────
    readonly property var kinds: ({
        image: ["png", "jpg", "jpeg", "gif", "webp", "bmp", "svg", "avif", "heic", "tif", "tiff", "ico"],
        video: ["mp4", "mkv", "webm", "mov", "avi", "m4v", "flv", "wmv"],
        audio: ["mp3", "flac", "ogg", "opus", "wav", "m4a", "aac"],
        archive: ["zip", "tar", "gz", "tgz", "xz", "bz2", "7z", "rar", "zst", "deb", "rpm", "appimage"],
        code: ["py", "js", "ts", "tsx", "jsx", "qml", "c", "h", "cpp", "hpp", "rs", "go", "java", "kt", "sh", "lua", "rb", "php", "cs", "swift", "dart", "html", "css", "scss", "json", "yaml", "yml", "toml", "xml", "sql"],
        doc: ["pdf", "doc", "docx", "odt", "rtf", "xls", "xlsx", "ods", "csv", "ppt", "pptx", "odp", "epub"],
        text: ["txt", "md", "log", "ini", "conf", "cfg", "env", "tex", "rst"]
    })
    function kindOf(name, isDir) {
        if (isDir) return "folder"
        const dot = name.lastIndexOf(".")
        const ext = dot > 0 ? name.slice(dot + 1).toLowerCase() : ""
        for (const k in kinds) if (kinds[k].includes(ext)) return k
        return "file"
    }
    readonly property var mimeIcons: ({
        folder: "folder", image: "image-x-generic", video: "video-x-generic", audio: "audio-x-generic",
        archive: "package-x-generic", code: "text-x-script", doc: "x-office-document", text: "text-x-generic", file: "text-x-generic"
    })
    function iconFor(name, isDir) {
        const k = kindOf(name, isDir)
        const ext = name.split(".").pop().toLowerCase()
        const specific = { pdf: "application-pdf", py: "text-x-python", html: "text-html", json: "application-json", md: "text-markdown",
                           deb: "application-x-deb", sh: "application-x-shellscript", zip: "application-zip", iso: "application-x-cd-image" }[ext]
        return (specific && Quickshell.iconPath(specific, true)) || Quickshell.iconPath(mimeIcons[k], true) || ""
    }
    // freedesktop thumbnail cache (filled by Nautilus/tumbler). We only point
    // an Image at thumbnails that exist, so missing ones don't spam the log.
    property var thumbs: ({})            // "large/<md5>.png" → true
    function cachedThumb(path) {
        const md5 = Qt.md5("file://" + encodeURI(path)) + ".png"
        for (const size of ["large", "normal"])
            if (thumbs[size + "/" + md5]) return "file://" + home + "/.cache/thumbnails/" + size + "/" + md5
        return ""
    }
    function refreshThumbs() { thumbList.running = true }
    Process {
        id: thumbList
        command: ["sh", "-c", "cd \"$HOME/.cache/thumbnails\" 2>/dev/null && ls -1 large normal 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = {}
                let dir = ""
                for (const l of text.split("\n")) {
                    if (l.endsWith(":")) { dir = l.slice(0, -1); continue }
                    if (l && dir) out[dir + "/" + l] = true
                }
                root.thumbs = out
            }
        }
    }
    function size(b) {
        if (b < 1024) return b + " B"
        const u = ["KB", "MB", "GB", "TB"]
        let i = -1
        do { b /= 1024; i++ } while (b >= 1024 && i < u.length - 1)
        return (b >= 100 ? Math.round(b) : b.toFixed(1)) + " " + u[i]
    }

    // ── operations ─────────────────────────────────────────────────────────
    Component {
        id: op
        Process {
            id: proc
            property string what: ""
            stderr: StdioCollector { id: err }
            onExited: code => {
                root.busy = Math.max(0, root.busy - 1)
                const ok = code === 0
                if (!ok) Quickshell.execDetached(["notify-send", "-a", "Roamsa Files", "Couldn't " + proc.what, err.text.trim().slice(0, 300)])
                root.finished(proc.what, ok)
                proc.destroy()
            }
        }
    }
    function run(what, cmd) {
        const p = op.createObject(root, { command: cmd, what: what })
        root.busy++
        p.running = true
    }

    function open(path) { Quickshell.execDetached(["gio", "open", path]) }
    function openWith(path) { Quickshell.execDetached(["sh", "-c", "gtk-launch \"$(xdg-mime query default \"$(xdg-mime query filetype \"$1\")\")\" \"$1\" || gio open \"$1\"", "sh", path]) }
    function terminalHere(dir) { Quickshell.execDetached(["kitty", "--directory", dir]) }
    function trash(paths) { if (paths.length) run("move to Trash", ["gio", "trash", "--"].concat(paths)) }
    function emptyTrash() { run("empty the Trash", ["gio", "trash", "--empty"]) }
    // items in ~/.local/share/Trash/files go back where they came from
    function restore(paths) {
        for (const p of paths)
            run("restore " + baseName(p), ["gio", "trash", "--restore", "trash:///" + encodeURIComponent(baseName(p))])
    }
    function rename(path, newName) {
        if (!newName || newName.includes("/") || newName === baseName(path)) return
        run("rename " + baseName(path), ["gio", "rename", "--", path, newName])
    }
    function mkdir(dir, taken) {
        const name = freeName("New folder", taken)
        run("create a folder", ["mkdir", "--", join(dir, name)])
        return name
    }
    function newFile(dir, taken) {
        const name = freeName("New file.txt", taken)
        run("create a file", ["touch", "--", join(dir, name)])
        return name
    }
    function copy(paths) { root.clip = { paths: paths.slice(), cut: false } }
    function cut(paths) { root.clip = { paths: paths.slice(), cut: true } }
    // paste into `dir`; `taken` = names already there, so nothing is overwritten
    function paste(dir, taken) {
        if (!root.clip || !root.clip.paths.length) return
        const names = taken.slice()
        for (const src of root.clip.paths) {
            if (root.clip.cut && parent(src) === dir.replace(/\/+$/, "")) continue
            const name = freeName(baseName(src), names)
            names.push(name)
            const dest = join(dir, name)
            // coreutils, because gio can't copy folders recursively
            run((root.clip.cut ? "move " : "copy ") + baseName(src),
                root.clip.cut ? ["mv", "-T", "--", src, dest] : ["cp", "-a", "-T", "--", src, dest])
        }
        if (root.clip.cut) root.clip = null
    }
    function copyPath(paths) { Quickshell.execDetached(["wl-copy", paths.join("\n")]) }
}
