import QtQuick
import qs.config
import qs.services

// An app's icon. If the app has no icon (or it fails to load) Roamsa draws a
// monogram instead: the first letter on a coloured shape.
Item {
    id: root
    property var entry: null
    property string fallbackName: entry ? entry.name : "?"
    property int size: 36
    property int hue: 0

    implicitWidth: size
    implicitHeight: size

    readonly property string src: entry ? Apps.iconFor(entry) : ""

    Image {
        id: img
        anchors.fill: parent
        source: root.src
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        smooth: true
        mipmap: true
        visible: status === Image.Ready
        asynchronous: true
    }

    Item {
        anchors.fill: parent
        visible: img.status !== Image.Ready
        Geo {
            id: mono
            anchors.fill: parent
            kind: Theme.shapeFor(root.hue + 1)
            fill: Theme.accent(root.hue)
            stroke: Theme.outline
            strokeWidth: 2
        }
        Txt {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: mono.kind === "triangle" ? root.size * 0.12 : 0
            text: (root.fallbackName || "?").charAt(0).toUpperCase()
            color: Theme.onColor(Theme.accent(root.hue))
            weight: Font.Black
            font.pixelSize: root.size * 0.46
        }
    }
}
