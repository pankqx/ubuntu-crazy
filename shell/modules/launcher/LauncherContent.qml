import QtQuick
import qs.config
import qs.components
import qs.services

// The launcher. Search apps, or use the prefixes:
//   =  calculator     (=12*7+3)
//   ?  web search     (?bauhaus posters)
//   >  run a command  (>htop)
Item {
    id: root
    property bool open: true
    property string query: ""
    property string category: "all"
    property int selected: 0
    readonly property int columns: 6
    signal closeRequested()

    readonly property string mode: query.startsWith("=") ? "calc"
                                 : query.startsWith("?") ? "web"
                                 : query.startsWith(">") ? "run" : "apps"
    readonly property var results: mode === "apps" ? Apps.search(query, category) : []
    readonly property string calcResult: {
        if (mode !== "calc") return ""
        const expr = query.slice(1).replace(/×/g, "*").replace(/÷/g, "/").replace(/\^/g, "**")
        if (!/^[0-9+\-*/().%\s*]+$/.test(expr) || expr.trim() === "") return ""
        try {
            const v = Function("return (" + expr + ")")()
            return (typeof v === "number" && isFinite(v)) ? String(Math.round(v * 1e10) / 1e10) : ""
        } catch (e) { return "" }
    }

    function reset() { query = ""; category = "all"; selected = 0; field.text = ""; field.input.forceActiveFocus() }
    function activate() {
        if (mode === "calc") { if (calcResult) Launch.copy(calcResult) }
        else if (mode === "web") Launch.url("https://duckduckgo.com/?q=" + encodeURIComponent(query.slice(1).trim()))
        else if (mode === "run") Launch.terminal(query.slice(1).trim())
        else if (results.length) Apps.launch(results[Math.min(selected, results.length - 1)])
        root.closeRequested()
    }

    onOpenChanged: if (open) reset()

    // ── backdrop ────────────────────────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.bg, 0.94)
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        MouseArea { anchors.fill: parent; onClicked: root.closeRequested() }

        // giant faint shapes in the corners
        Geo { kind: "circle"; width: 520; height: 520; x: -180; y: parent.height - 340; fill: Theme.alpha(Theme.red, 0.12) }
        Geo { kind: "quarter"; width: 420; height: 420; x: parent.width - 420; y: 0; rotation: 90; fill: Theme.alpha(Theme.blue, 0.12) }
        Geo { kind: "triangle"; width: 300; height: 260; x: parent.width - 360; y: parent.height - 300; fill: Theme.alpha(Theme.yellow, 0.18) }
    }

    // ── the panel ───────────────────────────────────────────────────────────
    Island {
        id: panel
        width: Math.min(1120, root.width - 120)
        height: Math.min(760, root.height - 140)
        anchors.centerIn: parent
        lift: 8
        scale: root.open ? 1 : 0.85
        opacity: root.open ? 1 : 0
        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }

        MouseArea { anchors.fill: parent } // swallow clicks

        // header: Roo + greeting + search
        Row {
            id: header
            x: 28; y: 22
            spacing: 18
            Mascot {
                id: roo
                s: 70
                mood: root.mode === "calc" ? "surprised" : (root.query.length > 0 && root.results.length === 0 && root.mode === "apps" ? "busy" : "happy")
                visible: Settings.mascot
            }
            Column {
                spacing: 10
                anchors.verticalCenter: parent.verticalCenter
                Txt {
                    text: root.mode === "calc" ? "Let me do the maths."
                        : root.mode === "web" ? "Searching the web for you."
                        : root.mode === "run" ? "Running it in kitty."
                        : "Hey " + Settings.userName + ", what are we opening?"
                    weight: Font.Bold
                    font.pixelSize: Theme.size.xl
                }
                Field {
                    id: field
                    width: panel.width - header.x * 2 - (roo.visible ? roo.width + header.spacing : 0) - panel.lift
                    placeholder: "Search apps   ·   = maths   ·   ? web   ·   > command"
                    onTextChanged: { root.query = text; root.selected = 0 }
                    onAccepted: root.activate()
                    onKeyPressed: e => {
                        const n = root.results.length
                        if (e.key === Qt.Key_Escape) { root.closeRequested(); e.accepted = true }
                        else if (e.key === Qt.Key_Right) { root.selected = Math.min(n - 1, root.selected + 1); e.accepted = true }
                        else if (e.key === Qt.Key_Left) { root.selected = Math.max(0, root.selected - 1); e.accepted = true }
                        else if (e.key === Qt.Key_Down) { root.selected = Math.min(n - 1, root.selected + root.columns); e.accepted = true }
                        else if (e.key === Qt.Key_Up) { root.selected = Math.max(0, root.selected - root.columns); e.accepted = true }
                        else if (e.key === Qt.Key_Tab) {
                            const keys = Apps.categories.map(c => c.key)
                            root.category = keys[(keys.indexOf(root.category) + 1) % keys.length]
                            root.selected = 0
                            e.accepted = true
                        }
                    }
                }
            }
        }

        // category chips
        Flow {
            id: chips
            visible: root.mode === "apps"
            x: 28
            anchors.top: header.bottom
            anchors.topMargin: 18
            width: panel.width - 56
            spacing: 10
            Repeater {
                model: Apps.categories
                Rectangle {
                    required property var modelData
                    required property int index
                    readonly property bool on: root.category === modelData.key
                    height: 34
                    width: chipRow.implicitWidth + 22
                    color: on ? Theme.accent(index) : Theme.surface
                    border.color: Theme.outline
                    border.width: 2
                    Behavior on color { ColorAnimation { duration: Theme.fast } }
                    Row {
                        id: chipRow
                        anchors.centerIn: parent
                        spacing: 7
                        Geo {
                            kind: modelData.shape
                            width: 12; height: 12
                            fill: on ? Theme.onColor(Theme.accent(index)) : Theme.accent(index)
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Txt {
                            text: modelData.label
                            weight: Font.DemiBold
                            font.pixelSize: Theme.size.sm
                            color: on ? Theme.onColor(Theme.accent(index)) : Theme.ink
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { root.category = modelData.key; root.selected = 0; field.input.forceActiveFocus() }
                    }
                }
            }
        }

        // app grid
        GridView {
            id: grid
            visible: root.mode === "apps"
            x: 22
            anchors.top: chips.bottom
            anchors.topMargin: 18
            anchors.bottom: footer.top
            anchors.bottomMargin: 10
            width: panel.width - 44 - panel.lift
            clip: true
            cellWidth: Math.floor(width / root.columns)
            cellHeight: 132
            model: root.results
            currentIndex: root.selected
            boundsBehavior: Flickable.StopAtBounds
            highlightFollowsCurrentItem: false

            delegate: Item {
                id: cellItem
                required property var modelData
                required property int index
                width: grid.cellWidth
                height: grid.cellHeight
                readonly property bool sel: index === root.selected
                readonly property bool hot: sel || area.containsMouse

                // staggered pop-in every time the launcher opens
                scale: root.open ? 1 : 0.4
                opacity: root.open ? 1 : 0
                Behavior on scale { SequentialAnimation { PauseAnimation { duration: Math.min(cellItem.index, 18) * 14 } NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.4 } } }
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }

                Item {
                    id: tile
                    width: 76; height: 76
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8 + (cellItem.hot ? -6 : 0)
                    Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                    Rectangle { // hard shadow
                        x: 5; y: 5; width: 72; height: 72
                        radius: shapeKind === "circle" ? 36 : 0
                        readonly property string shapeKind: cellItem.index % 3 === 1 ? "circle" : "square"
                        color: Theme.shadow
                        visible: cellItem.hot
                    }
                    Geo {
                        width: 72; height: 72
                        kind: cellItem.index % 3 === 1 ? "circle" : "square"
                        fill: cellItem.hot ? Theme.accent(cellItem.index) : Theme.surfaceAlt
                        stroke: Theme.outline
                        strokeWidth: Theme.stroke
                        Behavior on fill { ColorAnimation { duration: Theme.fast } }
                    }
                    AppIcon {
                        x: 14; y: 14
                        size: 44
                        entry: cellItem.modelData
                        hue: cellItem.index
                    }
                }
                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: tile.bottom
                    anchors.topMargin: 8
                    width: parent.width - 12
                    horizontalAlignment: Text.AlignHCenter
                    text: cellItem.modelData.name
                    weight: cellItem.sel ? Font.Bold : Font.Medium
                    font.pixelSize: Theme.size.sm
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.selected = cellItem.index
                    onClicked: { Apps.launch(cellItem.modelData); root.closeRequested() }
                }
            }
        }

        // empty / special states
        Column {
            visible: root.mode !== "apps" || root.results.length === 0
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 60
            spacing: 14
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.mode === "calc" ? (root.calcResult !== "" ? "= " + root.calcResult : "…")
                    : root.mode === "web" ? "↵  search “" + root.query.slice(1).trim() + "”"
                    : root.mode === "run" ? "↵  run  " + root.query.slice(1).trim()
                    : "Nothing called “" + root.query + "”"
                weight: Font.Black
                font.pixelSize: root.mode === "calc" ? Theme.size.hero : Theme.size.xl
                color: root.mode === "calc" ? Theme.blue : Theme.ink
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.mode === "calc" ? "Enter copies the answer" : root.mode === "apps" ? "Try = for maths or ? to search the web" : "Enter to go · Esc to close"
                color: Theme.inkSoft
            }
        }

        // footer: quick actions
        Row {
            id: footer
            x: 28
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18 + panel.lift
            spacing: 12
            TButton { text: "Pulse"; icon: "pulse"; onClicked: { Panels.monitor = true; root.closeRequested() } }
            TButton { text: "Studio"; icon: "palette"; onClicked: { Panels.show("studio") } }
            TButton { text: "Lock"; icon: "lock"; onClicked: { root.closeRequested(); Session.lock() } }
            TButton { text: "Power"; icon: "power"; tint: Theme.red; onClicked: Panels.show("power") }
        }
        Txt {
            anchors.right: parent.right
            anchors.rightMargin: 28 + panel.lift
            anchors.verticalCenter: footer.verticalCenter
            text: root.results.length + " apps  ·  ←↑↓→ move  ·  Tab category  ·  Esc close"
            color: Theme.inkSoft
            font.pixelSize: Theme.size.sm
        }
    }
}
