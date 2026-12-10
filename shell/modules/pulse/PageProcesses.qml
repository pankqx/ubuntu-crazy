import QtQuick
import qs.config
import qs.components
import qs.services

// Every process, sortable and searchable. Select one, then End task (polite)
// or Force kill (immediate), just like Windows' Task Manager.
Item {
    id: root
    property string filter: ""
    property string sortKey: "cpu"
    property bool desc: true
    property bool onlyMine: true
    property int selectedPid: -1
    property bool confirmKill: false

    readonly property var rows: {
        const q = filter.toLowerCase()
        let list = Stats.procs.filter(p => (!onlyMine || p.mine) && (!q || p.name.toLowerCase().includes(q) || p.cmd.toLowerCase().includes(q) || String(p.pid) === q))
        const k = sortKey, d = desc ? -1 : 1
        list.sort((a, b) => (a[k] < b[k] ? -1 : a[k] > b[k] ? 1 : 0) * d)
        return list
    }
    readonly property var selected: Stats.procs.find(p => p.pid === selectedPid) ?? null

    readonly property var columns: [
        { key: "name", label: "Name", w: 0.30 },
        { key: "pid", label: "PID", w: 0.09 },
        { key: "user", label: "User", w: 0.12 },
        { key: "cpu", label: "CPU", w: 0.19 },
        { key: "rss", label: "Memory", w: 0.19 },
        { key: "threads", label: "Threads", w: 0.11 }
    ]

    // toolbar
    Row {
        id: tools
        width: parent.width
        spacing: 12
        Field {
            width: parent.width * 0.42
            height: 46
            placeholder: "Find a process…"
            onTextChanged: root.filter = text
        }
        Row {
            spacing: 8
            anchors.verticalCenter: parent.verticalCenter
            Toggle { checked: root.onlyMine; onToggled: c => root.onlyMine = c; anchors.verticalCenter: parent.verticalCenter }
            Txt { text: "Only my apps"; anchors.verticalCenter: parent.verticalCenter }
        }
        Item { width: Math.max(0, tools.width - parent.width * 0.42 - (Settings.aiEnabled ? 680 : 520)); height: 1 }
        // ask Sentinel what this process is and whether it is safe to end
        TButton {
            text: "Explain"
            icon: "sparkle"
            visible: Settings.aiEnabled && !!root.selected
            onClicked: {
                const p = root.selected
                Ai.explain(`process "${p.name}" (pid ${p.pid}, user ${p.user}, state ${p.state}), CPU ${(p.cpu * 100).toFixed(1)}%, `
                         + `memory ${Stats.bytes(p.rss)}, ${p.threads} threads, command: ${p.cmd}`)
            }
        }
        TButton {
            text: root.confirmKill ? "Sure? Force kill" : "Force kill"
            icon: "kill"
            tint: root.confirmKill ? Theme.danger : Theme.surface
            visible: !!root.selected
            onClicked: {
                if (!root.confirmKill) { root.confirmKill = true; return }
                Stats.kill(root.selectedPid, true); root.confirmKill = false
            }
        }
        TButton {
            text: "End task"
            icon: "close"
            active: !!root.selected
            activeColor: Theme.danger
            onClicked: if (root.selected) Stats.kill(root.selectedPid, false)
        }
    }

    // header
    Rectangle {
        id: header
        anchors.top: tools.bottom
        anchors.topMargin: 14
        width: parent.width
        height: 38
        color: Theme.cyber ? Theme.alpha(Theme.hero, 0.1) : Theme.ink
        border.color: Theme.cyber ? Theme.alpha(Theme.hero, 0.4) : "transparent"
        border.width: Theme.cyber ? 1 : 0
        Row {
            anchors.fill: parent
            anchors.leftMargin: 12
            Repeater {
                model: root.columns
                Item {
                    required property var modelData
                    width: (header.width - 12) * modelData.w
                    height: header.height
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Txt { text: modelData.label; caps: true; color: Theme.cyber ? Theme.hero : Theme.bg; weight: Font.Bold; font.pixelSize: Theme.size.xs }
                        Geo {
                            visible: root.sortKey === modelData.key
                            kind: "triangle"; width: 10; height: 9
                            rotation: root.desc ? 180 : 0
                            fill: Theme.cyber ? Theme.hero : Theme.yellow
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.sortKey === modelData.key) root.desc = !root.desc
                            else { root.sortKey = modelData.key; root.desc = modelData.key !== "name" && modelData.key !== "user" }
                        }
                    }
                }
            }
        }
    }

    ListView {
        id: list
        anchors.top: header.bottom
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        model: root.rows
        boundsBehavior: Flickable.StopAtBounds
        delegate: Rectangle {
            id: rowItem
            required property var modelData
            required property int index
            readonly property bool sel: modelData.pid === root.selectedPid
            width: list.width
            height: 34
            color: sel ? Theme.alpha(Theme.hero, 0.22) : (index % 2 ? Theme.surface : Theme.alpha(Theme.surfaceAlt, 0.5))
            border.color: sel ? Theme.outline : "transparent"
            border.width: sel ? 2 : 0

            Row {
                anchors.fill: parent
                anchors.leftMargin: 12
                // name (+ a shape keyed to the first letter, for quick scanning)
                Item {
                    width: (list.width - 12) * root.columns[0].w; height: parent.height
                    Geo {
                        width: 10; height: 10
                        kind: Theme.shapeFor(rowItem.modelData.name.charCodeAt(0))
                        fill: Theme.accent(rowItem.modelData.name.charCodeAt(0) + 1)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Txt { x: 18; width: parent.width - 24; text: rowItem.modelData.name; weight: Font.DemiBold; font.pixelSize: Theme.size.sm; anchors.verticalCenter: parent.verticalCenter }
                }
                Txt { width: (list.width - 12) * root.columns[1].w; text: rowItem.modelData.pid; numeric: true; font.pixelSize: Theme.size.sm; color: Theme.inkSoft; anchors.verticalCenter: parent.verticalCenter }
                Txt { width: (list.width - 12) * root.columns[2].w; text: rowItem.modelData.user; font.pixelSize: Theme.size.sm; color: Theme.inkSoft; anchors.verticalCenter: parent.verticalCenter }
                // CPU with an inline bar
                Item {
                    width: (list.width - 12) * root.columns[3].w; height: parent.height
                    Rectangle {
                        width: parent.width * 0.5; height: 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.surfaceAlt
                        Rectangle { width: parent.width * Math.min(1, rowItem.modelData.cpu * 3); height: parent.height; color: rowItem.modelData.cpu > 0.25 ? Theme.red : Theme.yellow }
                    }
                    Txt { x: parent.width * 0.56; text: (rowItem.modelData.cpu * 100).toFixed(1) + "%"; numeric: true; font.pixelSize: Theme.size.sm; anchors.verticalCenter: parent.verticalCenter }
                }
                Item {
                    width: (list.width - 12) * root.columns[4].w; height: parent.height
                    Rectangle {
                        width: parent.width * 0.5; height: 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.surfaceAlt
                        Rectangle { width: parent.width * Math.min(1, rowItem.modelData.mem * 8); height: parent.height; color: Theme.blue }
                    }
                    Txt { x: parent.width * 0.56; text: Stats.bytes(rowItem.modelData.rss); numeric: true; font.pixelSize: Theme.size.sm; anchors.verticalCenter: parent.verticalCenter }
                }
                Txt { width: (list.width - 12) * root.columns[5].w; text: rowItem.modelData.threads; numeric: true; font.pixelSize: Theme.size.sm; color: Theme.inkSoft; anchors.verticalCenter: parent.verticalCenter }
            }
            MouseArea {
                anchors.fill: parent
                onClicked: { root.selectedPid = rowItem.modelData.pid; root.confirmKill = false }
            }
        }
    }
}
