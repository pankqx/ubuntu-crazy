pragma Singleton
import QtQuick
// Preview stand-in for Fs: same helpers, no file operations. The sample
// folder is made by tools/preview/make-sample-home.sh.
QtObject {
    id: root
    readonly property string home: "/tmp/roamsa-home"
    readonly property string trashDir: home + "/.local/share/Trash/files"
    property var bookmarks: [{ label: "ubuntu-crazy", path: "/tmp/roamsa-home/Projects/ubuntu-crazy" }]
    property var clip: ({ paths: ["/tmp/roamsa-home/notes.md"], cut: true })
    property int busy: 0
    property var xdg: ({})
    readonly property var places: [
        { label: "Home", path: home, icon: "home" },
        { label: "Desktop", path: home + "/Desktop", icon: "desktop" },
        { label: "Documents", path: home + "/Documents", icon: "notes" },
        { label: "Downloads", path: home + "/Downloads", icon: "download" },
        { label: "Pictures", path: home + "/Pictures", icon: "camera" },
        { label: "Music", path: home + "/Music", icon: "volume" },
        { label: "Videos", path: home + "/Videos", icon: "play" },
        { label: "Trash", path: trashDir, icon: "trash" }
    ]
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
        return (specific && "") || "" || ""
    }
    // freedesktop thumbnail cache (filled by Nautilus/tumbler), if present
    function cachedThumb(path) {
        const uri = "file://" + encodeURI(path)
        return "file://" + home + "/.cache/thumbnails/large/" + Qt.md5(uri) + ".png"
    }
    function size(b) {
        if (b < 1024) return b + " B"
        const u = ["KB", "MB", "GB", "TB"]
        let i = -1
        do { b /= 1024; i++ } while (b >= 1024 && i < u.length - 1)
        return (b >= 100 ? Math.round(b) : b.toFixed(1)) + " " + u[i]
    }

    function open(p) {}
    function openWith(p) {}
    function terminalHere(d) {}
    function trash(p) {}
    function emptyTrash() {}
    function restore(p) {}
    function rename(p, n) {}
    function mkdir(d, t) { return "New folder" }
    function newFile(d, t) { return "New file.txt" }
    function copy(p) {}
    function cut(p) {}
    function paste(d, t) {}
    function copyPath(p) {}
}
