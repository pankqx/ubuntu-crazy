import QtQuick
import qs.config
import qs.components
import qs.services

// The right-hand panel: a big preview and the facts about the selection,
// or about the folder when nothing is selected.
Rectangle {
    id: root
    property string folderPath: ""
    property int folderCount: 0
    property var items: []
    signal rename()

    readonly property var one: items.length === 1 ? items[0] : null
    readonly property var disk: {
        let best = null
        for (const d of Stats.disks) if ((folderPath + "/").startsWith(d.mount === "/" ? "/" : d.mount + "/") && (!best || d.mount.length > best.mount.length)) best = d
        return best
    }

    color: Theme.cyber ? Theme.alpha(Theme.surface, 0.6) : Theme.surface
    border.color: Theme.cyber ? Theme.line : Theme.outline
    border.width: Theme.cyber ? 1 : Theme.stroke
    clip: true

    Column {
        x: 18; y: 18
        width: root.width - 36
        spacing: 12

        Txt { text: root.items.length ? (root.items.length === 1 ? "SELECTED" : root.items.length + " SELECTED") : "THIS FOLDER"; caps: true; font.pixelSize: 10; color: Theme.inkSoft }

        // preview
        Item {
            width: parent.width; height: 190
            ChamferRect { visible: Theme.cyber; anchors.fill: parent; cut: 14; scanlines: true; fill: Theme.alpha(Theme.bg, 0.6) }
            Rectangle { visible: !Theme.cyber; anchors.fill: parent; color: Theme.surfaceSunk; border.color: Theme.outline; border.width: 2 }
            FileThumb {
                anchors.centerIn: parent
                width: parent.width - 40; height: parent.height - 40
                size: Math.min(width, height)
                item: root.one ?? { name: Fs.baseName(root.folderPath), path: root.folderPath, dir: true, size: 0, kind: "folder" }
            }
            // a stack for multi-select
            Txt {
                visible: root.items.length > 1
                anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 12
                text: "×" + root.items.length; numeric: true; font.pixelSize: 22; weight: Font.Bold; color: Theme.hero
            }
        }

        Txt {
            width: parent.width
            text: root.one ? root.one.name : root.items.length > 1 ? root.items.length + " items" : Fs.baseName(root.folderPath)
            wrapMode: Text.WrapAnywhere; maximumLineCount: 3; elide: Text.ElideRight
            font.pixelSize: 17; weight: Font.Bold
            color: Theme.cyber ? Theme.hero : Theme.ink
        }

        Grid {
            columns: 2; columnSpacing: 12; rowSpacing: 6
            Repeater {
                model: {
                    if (root.one) return [
                        ["Kind", root.one.dir ? "Folder" : root.one.kind.charAt(0).toUpperCase() + root.one.kind.slice(1)],
                        ["Size", root.one.dir ? "—" : Fs.size(root.one.size)],
                        ["Modified", Qt.formatDateTime(root.one.modified, "dd MMM yyyy, hh:mm")],
                        ["Where", Fs.pretty(Fs.parent(root.one.path))]
                    ]
                    if (root.items.length > 1) {
                        const files = root.items.filter(i => !i.dir)
                        return [["Folders", String(root.items.length - files.length)], ["Files", String(files.length)], ["Total", Fs.size(files.reduce((a, i) => a + i.size, 0))]]
                    }
                    return [
                        ["Items", String(root.folderCount)],
                        ["Path", Fs.pretty(root.folderPath)],
                        ["Drive", root.disk ? (root.disk.mount === "/" ? "System" : root.disk.mount) : "—"],
                        ["Free", root.disk ? Stats.bytes(root.disk.total - root.disk.used) + " of " + Stats.bytes(root.disk.total) : "—"]
                    ]
                }
                delegate: Repeater {
                    required property var modelData
                    model: 2
                    Txt {
                        required property int index
                        width: index === 0 ? 70 : root.width - 36 - 82
                        text: modelData[index]
                        numeric: Theme.cyber && index === 1
                        caps: index === 0
                        font.pixelSize: index === 0 ? 10 : 12
                        color: index === 0 ? Theme.inkSoft : Theme.ink
                        wrapMode: Text.WrapAnywhere
                        elide: Text.ElideNone
                    }
                }
            }
        }
        SegBar {
            visible: !root.items.length && !!root.disk
            width: parent.width; height: 8; segments: 30
            value: root.disk ? root.disk.pct : 0
        }

        Flow {
            width: parent.width
            spacing: 8
            visible: root.items.length > 0
            TButton { visible: !!root.one; text: root.one && root.one.dir ? "Open" : "Open"; icon: "play"; fontSize: 12; onClicked: Fs.open(root.one.path) }
            TButton { visible: !!root.one; text: "Rename"; icon: "edit"; fontSize: 12; onClicked: root.rename() }
            TButton { text: "Copy path"; icon: "copy"; fontSize: 12; onClicked: Fs.copyPath(root.items.map(i => i.path)) }
            TButton { text: "Trash"; icon: "trash"; fontSize: 12; accent: Theme.danger; onClicked: Fs.trash(root.items.map(i => i.path)) }
        }
        // Sentinel reads it for you
        Item {
            width: parent.width; height: 64
            visible: Settings.aiEnabled
            ChamferRect { anchors.fill: parent; cut: 10; scanlines: false; brackets: false; glow: ask.containsMouse; hot: ask.containsMouse; fill: Theme.alpha(Theme.hero, 0.06) }
            Mascot { x: 6; anchors.verticalCenter: parent.verticalCenter; s: 48; mood: ask.containsMouse ? "happy" : "idle"; load: 0.2 }
            Column {
                x: 62; anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 70
                Txt { text: root.one ? "Summarise with Sentinel" : "Describe this folder"; weight: Font.Bold; font.pixelSize: 13; color: Theme.cyber ? Theme.hero : Theme.ink }
                Txt { text: "Runs on your own model"; font.pixelSize: 11; color: Theme.inkSoft }
            }
            MouseArea { id: ask; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ai.summarize(root.one ? root.one.path : root.folderPath) }
        }
    }
}
