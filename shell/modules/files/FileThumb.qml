import QtQuick
import qs.config
import qs.components
import qs.services

// The picture for a file: the image itself, a cached system thumbnail, the
// icon theme's icon, or (last resort) a Roamsa glyph.
Item {
    id: root
    property var item: null
    property int size: 72
    readonly property string kind: item ? item.kind : "file"
    readonly property bool isImage: kind === "image" && item && item.size < 60e6
    readonly property string icon: item ? Fs.iconFor(item.name, item.dir) : ""

    Image {
        id: pic
        anchors.fill: parent
        visible: status === Image.Ready
        source: !root.item ? "" : root.isImage ? "file://" + root.item.path
              : (root.kind === "video" || root.kind === "doc") ? Fs.cachedThumb(root.item.path) : ""
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        cache: true
        smooth: true
    }
    // a thin neon frame around real pictures in OVERCLOCK
    Rectangle {
        visible: Theme.cyber && pic.visible
        x: (parent.width - pic.paintedWidth) / 2 - 1; y: (parent.height - pic.paintedHeight) / 2 - 1
        width: pic.paintedWidth + 2; height: pic.paintedHeight + 2
        color: "transparent"; border.color: Theme.alpha(Theme.hero, 0.5); border.width: 1
    }
    Image {
        id: themed
        anchors.centerIn: parent
        width: root.size * 0.8; height: width
        visible: !pic.visible && status === Image.Ready && !(Theme.cyber && root.item && root.item.dir)
        source: root.icon
        sourceSize: Qt.size(width * 2, height * 2)
        asynchronous: true
    }
    // folders in OVERCLOCK, and anything without an icon: our own glyphs
    Glyph {
        anchors.centerIn: parent
        visible: !pic.visible && !themed.visible
        size: root.size * 0.78
        name: root.kind === "folder" ? (Theme.cyber ? "folder-line" : "folder") : root.kind === "image" ? "camera" : root.kind === "video" ? "play"
            : root.kind === "audio" ? "volume" : root.kind === "code" ? "terminal" : root.kind === "archive" ? "drive" : "file"
        weight: Theme.cyber ? 1.4 : 2
        color: root.kind === "folder" ? (Theme.cyber ? Theme.hero : Theme.blue) : Theme.inkSoft
        accent: Theme.cyber ? (root.kind === "folder" ? Theme.hero : Theme.p.c2) : Theme.yellow
    }
}
