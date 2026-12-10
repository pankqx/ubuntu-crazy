import QtQuick
import Qt.labs.folderlistmodel
import qs.config
import qs.components
import qs.services

// ROAMSA FILES — the file explorer (Super+E).
//   Enter open · Backspace / Alt+↑ up · Alt+← → history · Ctrl+L type a path
//   Ctrl+F search · Ctrl+H hidden · Ctrl+1/2 grid/list · Ctrl+A all
//   Ctrl+C / X / V copy, cut, paste · F2 rename · Delete → Trash
//   Ctrl+Shift+N new folder · Ctrl+T terminal here · Ctrl+I details
Rectangle {
    id: root
    color: Theme.bg
    implicitWidth: 1240
    implicitHeight: 780

    property string path: Fs.home
    property var back: []
    property var fwd: []
    property string view: Settings.filesView
    property bool showHidden: Settings.filesHidden
    property string sortKey: "name"
    property bool sortDesc: false
    property string query: ""
    property var selected: ({})          // path → true
    property string anchorPath: ""
    property string renaming: ""
    property bool details: true
    property bool editingPath: false
    property var raw: []

    readonly property bool inTrash: path === Fs.trashDir
    readonly property var selPaths: Object.keys(selected)
    readonly property var selItems: items.filter(i => selected[i.path])
    readonly property var names: raw.map(i => i.name)
    readonly property var items: {
        const q = query.trim().toLowerCase()
        let list = q ? raw.filter(i => i.name.toLowerCase().includes(q)) : raw.slice()
        const k = sortKey, d = sortDesc ? -1 : 1
        list.sort((a, b) => {
            if (a.dir !== b.dir) return a.dir ? -1 : 1
            if (k === "size") return d * (a.size - b.size)
            if (k === "modified") return d * (a.modified - b.modified)
            if (k === "kind") return d * (a.kind.localeCompare(b.kind) || a.name.localeCompare(b.name))
            return d * a.name.localeCompare(b.name, undefined, { numeric: true, sensitivity: "base" })
        })
        return list
    }

    // ── navigation ─────────────────────────────────────────────────────────
    function go(p, keepHistory) {
        p = (p || "/").replace(/\/+$/, "") || "/"
        if (p.startsWith("~")) p = Fs.home + p.slice(1)
        if (p === path) return
        if (!keepHistory) { back = back.concat([path]); fwd = [] }
        path = p
        selected = ({}); query = ""; renaming = ""; editingPath = false
        searchField.text = ""
        keys.forceActiveFocus()
    }
    function goBack() { if (back.length) { fwd = fwd.concat([path]); const p = back[back.length - 1]; back = back.slice(0, -1); go(p, true) } }
    function goForward() { if (fwd.length) { back = back.concat([path]); const p = fwd[fwd.length - 1]; fwd = fwd.slice(0, -1); go(p, true) } }
    function up() { if (path !== "/") go(Fs.parent(path)) }
    function activate(item) {
        if (!item) return
        if (item.dir) go(item.path)
        else Fs.open(item.path)
    }

    // ── selection ──────────────────────────────────────────────────────────
    function click(item, mods) {
        const s = Object.assign({}, selected)
        if (mods & Qt.ControlModifier) {
            if (s[item.path]) delete s[item.path]; else s[item.path] = true
            anchorPath = item.path
        } else if ((mods & Qt.ShiftModifier) && anchorPath) {
            const a = items.findIndex(i => i.path === anchorPath), b = items.findIndex(i => i.path === item.path)
            for (let i = Math.min(a, b); i <= Math.max(a, b); i++) s[items[i].path] = true
        } else {
            for (const k in s) delete s[k]
            s[item.path] = true
            anchorPath = item.path
        }
        selected = s
        keys.forceActiveFocus()
    }
    function selectAll() { const s = {}; for (const i of items) s[i.path] = true; selected = s }
    function selectName(name) { const s = {}; s[Fs.join(path, name)] = true; selected = s; anchorPath = Fs.join(path, name) }
    function moveSel(step) {
        if (!items.length) return
        let i = items.findIndex(x => x.path === anchorPath)
        i = Math.max(0, Math.min(items.length - 1, i < 0 ? 0 : i + step))
        const s = {}; s[items[i].path] = true; selected = s; anchorPath = items[i].path;
        if (view === "grid") grid.positionViewAtIndex(i, GridView.Contain)
        else list.positionViewAtIndex(i, ListView.Contain)
    }

    function startRename() { if (selPaths.length === 1) renaming = selPaths[0] }
    function finishRename(text) {
        const p = renaming
        renaming = ""
        if (p && text.trim()) { Fs.rename(p, text.trim()); Qt.callLater(() => selectName(text.trim())) }
        keys.forceActiveFocus()
    }
    function newFolder() { const n = Fs.mkdir(path, names); renameSoon.name = n; renameSoon.restart() }
    Timer { id: renameSoon; property string name: ""; interval: 350; onTriggered: { root.selectName(name); root.renaming = Fs.join(root.path, name) } }

    // ── the folder ─────────────────────────────────────────────────────────
    FolderListModel {
        id: folder
        folder: "file://" + root.path
        showDirsFirst: true
        showHidden: root.showHidden
        showDotAndDotDot: false
        sortField: FolderListModel.Unsorted
        onStatusChanged: if (status === FolderListModel.Ready) rebuild.restart()
        onCountChanged: rebuild.restart()
    }
    Connections {
        target: folder
        function onDataChanged() { rebuild.restart() }
        function onRowsInserted() { rebuild.restart() }
        function onRowsRemoved() { rebuild.restart() }
    }
    Timer {
        id: rebuild
        interval: 40
        onTriggered: {
            const out = []
            for (let i = 0; i < folder.count; i++) {
                const name = folder.get(i, "fileName")
                const dir = folder.get(i, "fileIsDir")
                out.push({ name: name, path: folder.get(i, "filePath"), dir: dir, size: dir ? 0 : folder.get(i, "fileSize"),
                           modified: folder.get(i, "fileModified"), kind: Fs.kindOf(name, dir) })
            }
            root.raw = out
            // drop selections that vanished
            const s = {}
            for (const i of out) if (root.selected[i.path]) s[i.path] = true
            if (Object.keys(s).length !== root.selPaths.length) root.selected = s
        }
    }

    // ── keyboard ───────────────────────────────────────────────────────────
    Item {
        id: keys
        focus: true
        Keys.onPressed: e => {
            const ctrl = e.modifiers & Qt.ControlModifier, alt = e.modifiers & Qt.AltModifier, shift = e.modifiers & Qt.ShiftModifier
            const cols = root.view === "grid" ? Math.max(1, Math.floor(grid.width / grid.cellWidth)) : 1
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (root.selItems.length === 1) root.activate(root.selItems[0]); else root.selItems.filter(i => !i.dir).forEach(i => Fs.open(i.path)) }
            else if (e.key === Qt.Key_Backspace || (alt && e.key === Qt.Key_Up)) root.up()
            else if (alt && e.key === Qt.Key_Left) root.goBack()
            else if (alt && e.key === Qt.Key_Right) root.goForward()
            else if (e.key === Qt.Key_Right) root.moveSel(1)
            else if (e.key === Qt.Key_Left) root.moveSel(-1)
            else if (e.key === Qt.Key_Down) root.moveSel(cols)
            else if (e.key === Qt.Key_Up) root.moveSel(-cols)
            else if (ctrl && e.key === Qt.Key_L) { root.editingPath = true; pathField.text = Fs.pretty(root.path); pathField.input.forceActiveFocus(); pathField.input.selectAll() }
            else if (ctrl && e.key === Qt.Key_F) searchField.input.forceActiveFocus()
            else if (ctrl && e.key === Qt.Key_H) Settings.filesHidden = !Settings.filesHidden
            else if (ctrl && e.key === Qt.Key_1) Settings.filesView = "grid"
            else if (ctrl && e.key === Qt.Key_2) Settings.filesView = "list"
            else if (ctrl && e.key === Qt.Key_A) root.selectAll()
            else if (ctrl && e.key === Qt.Key_C) Fs.copy(root.selPaths)
            else if (ctrl && e.key === Qt.Key_X) Fs.cut(root.selPaths)
            else if (ctrl && e.key === Qt.Key_V) Fs.paste(root.path, root.names)
            else if (ctrl && shift && e.key === Qt.Key_N) root.newFolder()
            else if (ctrl && e.key === Qt.Key_T) Fs.terminalHere(root.path)
            else if (ctrl && e.key === Qt.Key_I) root.details = !root.details
            else if (e.key === Qt.Key_F2) root.startRename()
            else if (e.key === Qt.Key_Delete) Fs.trash(root.selPaths)
            else if (e.key === Qt.Key_Escape) { if (menu.visible) menu.visible = false; else if (root.query) { root.query = ""; searchField.text = "" } else root.selected = ({}) }
            else return
            e.accepted = true
        }
    }

    // ── toolbar ────────────────────────────────────────────────────────────
    Rectangle {
        id: bar
        width: parent.width
        height: 64
        color: Theme.surface
        border.color: Theme.cyber ? Theme.line : Theme.outline
        border.width: Theme.cyber ? 1 : Theme.stroke

        Row {
            id: nav
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Repeater {
                model: [
                    { icon: "back", on: root.back.length > 0, act: () => root.goBack() },
                    { icon: "forward", on: root.fwd.length > 0, act: () => root.goForward() },
                    { icon: "up", on: root.path !== "/", act: () => root.up() }
                ]
                Item {
                    required property var modelData
                    width: 38; height: 38
                    opacity: modelData.on ? 1 : 0.35
                    ChamferRect { visible: Theme.cyber; anchors.fill: parent; cut: 7; brackets: false; scanlines: false; glow: false; hot: navM.containsMouse && parent.modelData.on; fill: "transparent"; stroke: Theme.line }
                    Rectangle { visible: !Theme.cyber; anchors.fill: parent; color: navM.containsMouse ? Theme.surfaceAlt : "transparent"; border.color: Theme.outline; border.width: 2 }
                    Glyph { anchors.centerIn: parent; name: parent.modelData.icon; size: 20; color: Theme.cyber ? Theme.hero : Theme.ink }
                    MouseArea { id: navM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: if (parent.modelData.on) parent.modelData.act() }
                }
            }
        }

        // breadcrumb (click the empty part to type a path)
        Item {
            id: crumbs
            anchors.left: nav.right; anchors.leftMargin: 14
            anchors.right: tools.left; anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            height: 42
            ChamferRect { visible: Theme.cyber; anchors.fill: parent; cut: 8; brackets: false; scanlines: false; glow: false; fill: Theme.alpha(Theme.bg, 0.5); stroke: Theme.line }
            Rectangle { visible: !Theme.cyber; anchors.fill: parent; color: Theme.surfaceSunk; border.color: Theme.outline; border.width: 2 }
            MouseArea { anchors.fill: parent; cursorShape: Qt.IBeamCursor; onClicked: { root.editingPath = true; pathField.text = Fs.pretty(root.path); pathField.input.forceActiveFocus() } }
            Flickable {
                visible: !root.editingPath
                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                contentWidth: crumbRow.width
                contentX: Math.max(0, crumbRow.width - width)
                clip: true
                interactive: false
                Row {
                    id: crumbRow
                    height: parent.height
                    spacing: 2
                    Repeater {
                        model: {
                            const inHome = root.path === Fs.home || root.path.startsWith(Fs.home + "/")
                            const rest = inHome ? root.path.slice(Fs.home.length) : root.path
                            const parts = rest.split("/").filter(x => x)
                            const out = [{ label: inHome ? (Theme.cyber ? "~" : "Home") : "/", path: inHome ? Fs.home : "/" }]
                            let acc = inHome ? Fs.home : ""
                            for (const p of parts) { acc += "/" + p; out.push({ label: p, path: acc }) }
                            return out
                        }
                        Row {
                            required property var modelData
                            required property int index
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Txt { visible: index > 0; text: Theme.cyber ? "/" : "›"; color: Theme.inkFaint; numeric: Theme.cyber; anchors.verticalCenter: parent.verticalCenter }
                            Rectangle {
                                width: seg.implicitWidth + 14; height: 28
                                anchors.verticalCenter: parent.verticalCenter
                                color: segM.containsMouse ? Theme.alpha(Theme.hero, 0.14) : "transparent"
                                Txt {
                                    id: seg
                                    anchors.centerIn: parent
                                    text: parent.parent.modelData.label
                                    numeric: Theme.cyber
                                    weight: parent.parent.modelData.path === root.path ? Font.Bold : Font.Medium
                                    color: parent.parent.modelData.path === root.path ? (Theme.cyber ? Theme.hero : Theme.ink) : Theme.inkSoft
                                }
                                MouseArea { id: segM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(parent.parent.modelData.path) }
                            }
                        }
                    }
                }
            }
            Field {
                id: pathField
                visible: root.editingPath
                anchors.fill: parent
                icon: "folder"
                placeholder: "Type a path, ~ for home"
                onAccepted: root.go(text.trim())
                onKeyPressed: e => { if (e.key === Qt.Key_Escape) { root.editingPath = false; keys.forceActiveFocus(); e.accepted = true } }
                Connections {
                    target: pathField.input
                    function onActiveFocusChanged() { if (!pathField.input.activeFocus) root.editingPath = false }
                }
            }
        }

        Row {
            id: tools
            anchors.right: parent.right; anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Field {
                id: searchField
                width: 240; height: 42
                icon: "search"
                placeholder: "Filter this folder"
                onTextChanged: root.query = text
                onKeyPressed: e => { if (e.key === Qt.Key_Escape || e.key === Qt.Key_Down) { keys.forceActiveFocus(); e.accepted = true } }
            }
            Repeater {
                model: [
                    { icon: "grid", on: root.view === "grid", tip: "Grid", act: () => Settings.filesView = "grid" },
                    { icon: "list", on: root.view === "list", tip: "List", act: () => Settings.filesView = "list" },
                    { icon: "hidden", on: root.showHidden, tip: "Hidden files", act: () => Settings.filesHidden = !Settings.filesHidden },
                    { icon: "info", on: root.details, tip: "Details", act: () => root.details = !root.details }
                ]
                Item {
                    required property var modelData
                    width: 42; height: 42
                    Rectangle {
                        anchors.fill: parent
                        color: parent.modelData.on ? (Theme.cyber ? Theme.alpha(Theme.hero, 0.16) : Theme.hero) : (tM.containsMouse ? Theme.surfaceAlt : "transparent")
                        border.color: Theme.cyber ? (parent.modelData.on ? Theme.hero : Theme.line) : Theme.outline
                        border.width: Theme.cyber ? 1 : 2
                    }
                    Glyph { anchors.centerIn: parent; name: parent.modelData.icon; size: 20; color: parent.modelData.on && !Theme.cyber ? Theme.onColor(Theme.hero) : Theme.cyber && parent.modelData.on ? Theme.hero : Theme.ink; accent: Theme.cyber ? Theme.hero : Theme.red }
                    MouseArea { id: tM; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.modelData.act() }
                }
            }
        }
    }

    // ── sidebar ────────────────────────────────────────────────────────────
    Rectangle {
        id: side
        anchors.top: bar.bottom; anchors.bottom: status.top
        width: 230
        color: Theme.cyber ? Theme.alpha(Theme.surface, 0.6) : Theme.surface
        border.color: Theme.cyber ? Theme.line : Theme.outline
        border.width: Theme.cyber ? 1 : Theme.stroke

        Flickable {
            anchors.fill: parent; anchors.margins: 10
            contentHeight: sideCol.height
            clip: true
            Column {
                id: sideCol
                width: parent.width
                spacing: 2
                Txt { text: "PLACES"; caps: true; font.pixelSize: 10; color: Theme.inkSoft; leftPadding: 8; bottomPadding: 4 }
                Repeater {
                    model: Fs.places
                    SideItem { required property var modelData; width: sideCol.width; label: modelData.label; icon: modelData.icon; on: root.path === modelData.path; onClicked: root.go(modelData.path) }
                }
                Item { width: 1; height: 12 }
                Txt { text: "DRIVES"; caps: true; font.pixelSize: 10; color: Theme.inkSoft; leftPadding: 8; bottomPadding: 4 }
                Repeater {
                    model: Stats.disks
                    Column {
                        required property var modelData
                        width: sideCol.width
                        spacing: 3
                        SideItem {
                            width: parent.width
                            label: parent.modelData.mount === "/" ? "System" : parent.modelData.mount.split("/").pop()
                            sub: Stats.bytes(parent.modelData.total - parent.modelData.used) + " free"
                            icon: "drive"
                            on: root.path === parent.modelData.mount
                            onClicked: root.go(parent.modelData.mount)
                        }
                        SegBar { x: 40; width: parent.width - 52; height: 5; segments: 24; value: parent.modelData.pct; color: Theme.cyber ? Theme.hero : Theme.blue }
                        Item { width: 1; height: 6 }
                    }
                }
                Item { width: 1; height: 8; visible: Fs.bookmarks.length > 0 }
                Txt { visible: Fs.bookmarks.length > 0; text: "BOOKMARKS"; caps: true; font.pixelSize: 10; color: Theme.inkSoft; leftPadding: 8; bottomPadding: 4 }
                Repeater {
                    model: Fs.bookmarks
                    SideItem { required property var modelData; width: sideCol.width; label: modelData.label; icon: "star"; on: root.path === modelData.path; onClicked: root.go(modelData.path) }
                }
            }
        }
    }

    // ── the files ──────────────────────────────────────────────────────────
    Item {
        id: main
        anchors.top: bar.bottom; anchors.bottom: status.top
        anchors.left: side.right; anchors.right: info.left
        clip: true

        // background: click empty space to clear, right-click for folder menu
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: e => { root.selected = ({}); keys.forceActiveFocus(); if (e.button === Qt.RightButton) menu.openAt(null, e.x + main.x, e.y + main.y) }
        }

        // trash banner
        Rectangle {
            id: trashBar
            visible: root.inTrash
            width: parent.width; height: visible ? 48 : 0
            color: Theme.alpha(Theme.danger, 0.1)
            Txt { x: 18; anchors.verticalCenter: parent.verticalCenter; text: "Trash  ·  " + root.raw.length + " items"; weight: Font.Bold; color: Theme.danger }
            Row {
                anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                TButton { text: "Restore"; fontSize: 12; visible: root.selPaths.length > 0; onClicked: Fs.restore(root.selPaths) }
                TButton { text: "Empty Trash"; icon: "trash"; fontSize: 12; accent: Theme.danger; onClicked: Fs.emptyTrash() }
            }
        }

        // list header
        Row {
            id: listHead
            visible: root.view === "list"
            anchors.top: trashBar.bottom
            x: 16; height: visible ? 36 : 0
            Repeater {
                model: [{ k: "name", l: "Name", w: 0.5 }, { k: "size", l: "Size", w: 0.14 }, { k: "modified", l: "Modified", w: 0.22 }, { k: "kind", l: "Kind", w: 0.14 }]
                Item {
                    required property var modelData
                    width: (main.width - 32) * modelData.w; height: 36
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData.l + (root.sortKey === parent.modelData.k ? (root.sortDesc ? "  ▼" : "  ▲") : "")
                        caps: true; font.pixelSize: 11; weight: Font.Bold
                        color: root.sortKey === parent.modelData.k ? Theme.hero : Theme.inkSoft
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: { if (root.sortKey === parent.modelData.k) root.sortDesc = !root.sortDesc; else { root.sortKey = parent.modelData.k; root.sortDesc = parent.modelData.k !== "name" && parent.modelData.k !== "kind" } }
                    }
                }
            }
        }

        GridView {
            id: grid
            visible: root.view === "grid"
            anchors.top: trashBar.bottom; anchors.bottom: parent.bottom
            anchors.left: parent.left; anchors.right: parent.right
            anchors.margins: 12
            cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 136)))
            cellHeight: 148
            model: root.items
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            delegate: FileTile {
                required property var modelData
                required property int index
                width: grid.cellWidth; height: grid.cellHeight
                item: modelData
                selected: !!root.selected[modelData.path]
                renaming: root.renaming === modelData.path
                cut: !!Fs.clip && Fs.clip.cut && Fs.clip.paths.includes(modelData.path)
                onPicked: mods => root.click(modelData, mods)
                onOpened: root.activate(modelData)
                onMenu: (x, y) => { if (!root.selected[modelData.path]) root.click(modelData, 0); const p = mapToItem(root, x, y); menu.openAt(modelData, p.x, p.y) }
                onRenamed: text => root.finishRename(text)
                onRenameCancelled: { root.renaming = ""; keys.forceActiveFocus() }
            }
        }
        ListView {
            id: list
            visible: root.view === "list"
            anchors.top: listHead.bottom; anchors.bottom: parent.bottom
            anchors.left: parent.left; anchors.right: parent.right
            anchors.leftMargin: 8; anchors.rightMargin: 8
            model: root.items
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            delegate: FileRow {
                required property var modelData
                required property int index
                width: list.width; height: 34
                item: modelData
                stripe: index % 2 === 1
                selected: !!root.selected[modelData.path]
                renaming: root.renaming === modelData.path
                cut: !!Fs.clip && Fs.clip.cut && Fs.clip.paths.includes(modelData.path)
                onPicked: mods => root.click(modelData, mods)
                onOpened: root.activate(modelData)
                onMenu: (x, y) => { if (!root.selected[modelData.path]) root.click(modelData, 0); const p = mapToItem(root, x, y); menu.openAt(modelData, p.x, p.y) }
                onRenamed: text => root.finishRename(text)
                onRenameCancelled: { root.renaming = ""; keys.forceActiveFocus() }
            }
        }

        // empty states
        Column {
            anchors.centerIn: parent
            visible: folder.status === FolderListModel.Ready && root.items.length === 0
            spacing: 10
            Glyph { anchors.horizontalCenter: parent.horizontalCenter; name: root.query ? "search" : root.inTrash ? "trash" : "folder"; size: 64; color: Theme.inkFaint; accent: Theme.inkFaint }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: root.query ? "Nothing here matches “" + root.query + "”" : root.inTrash ? "Trash is empty" : "This folder is empty"; color: Theme.inkSoft; font.pixelSize: Theme.size.lg }
        }
    }

    // ── details ────────────────────────────────────────────────────────────
    FileDetails {
        id: info
        anchors.top: bar.bottom; anchors.bottom: status.top
        anchors.right: parent.right
        width: root.details ? 300 : 0
        visible: width > 0
        folderPath: root.path
        folderCount: root.raw.length
        items: root.selItems
        onRename: root.startRename()
    }

    // ── status line ────────────────────────────────────────────────────────
    Rectangle {
        id: status
        anchors.bottom: parent.bottom
        width: parent.width; height: 30
        color: Theme.surface
        border.color: Theme.cyber ? Theme.line : Theme.outline
        border.width: Theme.cyber ? 1 : 2
        Txt {
            x: 14; anchors.verticalCenter: parent.verticalCenter
            numeric: Theme.cyber; font.pixelSize: 11; color: Theme.inkSoft
            text: {
                const sel = root.selItems
                const n = root.items.length + " items" + (root.query ? " matching" : "")
                if (!sel.length) return n
                const bytes = sel.filter(i => !i.dir).reduce((a, i) => a + i.size, 0)
                return n + "  ·  " + sel.length + " selected" + (bytes ? "  ·  " + Fs.size(bytes) : "")
            }
        }
        Txt {
            anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
            numeric: Theme.cyber; font.pixelSize: 11; color: Fs.busy ? Theme.hero : Theme.inkSoft
            text: Fs.busy ? "WORKING… " + Fs.busy : Fs.clip ? (Fs.clip.cut ? "Cut " : "Copied ") + Fs.clip.paths.length + " · Ctrl+V to paste" : "Ctrl+L path · Ctrl+F filter · F2 rename · Del trash"
        }
    }

    // ── context menu ───────────────────────────────────────────────────────
    FileMenu {
        id: menu
        folderPath: root.path
        selection: root.selPaths
        canPaste: !!Fs.clip
        inTrash: root.inTrash
        onAction: (what, target) => {
            menu.visible = false
            const one = root.selItems.length === 1 ? root.selItems[0] : null
            if (what === "open") root.selItems.forEach(i => i.dir ? root.go(i.path) : Fs.open(i.path))
            else if (what === "openwith") Fs.openWith(one.path)
            else if (what === "terminal") Fs.terminalHere(one && one.dir ? one.path : root.path)
            else if (what === "copy") Fs.copy(root.selPaths)
            else if (what === "cut") Fs.cut(root.selPaths)
            else if (what === "paste") Fs.paste(one && one.dir ? one.path : root.path, one && one.dir ? [] : root.names)
            else if (what === "rename") root.startRename()
            else if (what === "copypath") Fs.copyPath(root.selPaths.length ? root.selPaths : [root.path])
            else if (what === "trash") Fs.trash(root.selPaths)
            else if (what === "restore") Fs.restore(root.selPaths)
            else if (what === "summarize") Ai.summarize(one ? one.path : root.path)
            else if (what === "newfolder") root.newFolder()
            else if (what === "newfile") { const n = Fs.newFile(root.path, root.names); renameSoon.name = n; renameSoon.restart() }
            else if (what === "details") root.details = true
            keys.forceActiveFocus()
        }
    }
}
