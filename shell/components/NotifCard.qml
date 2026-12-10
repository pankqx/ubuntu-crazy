import QtQuick
import Quickshell
import qs.config

// One notification. Urgency picks the shape on the left:
//   low = blue circle · normal = yellow square · critical = red triangle
Island {
    id: root
    property var n: null
    property bool compact: false
    signal dismissed()

    readonly property int urgency: n ? (n.urgency ?? 1) : 1
    readonly property color tone: Theme.cyber ? (urgency >= 2 ? Theme.danger : urgency === 0 ? Theme.p.c3 : Theme.hero)
                                              : urgency >= 2 ? Theme.red : urgency === 0 ? Theme.blue : Theme.yellow
    accent: tone

    implicitWidth: 380
    implicitHeight: Math.max(84, col.implicitHeight + 28) + lift
    lift: 4

    Rectangle { // urgency stripe (OVERCLOCK: a thin lit edge with a hex pip)
        width: Theme.cyber ? 3 : 44
        height: parent.height
        color: root.tone
        border.color: Theme.cyber ? root.tone : Theme.outline
        border.width: Theme.cyber ? 0 : Theme.stroke
        Geo {
            visible: !Theme.cyber
            anchors.horizontalCenter: parent.horizontalCenter
            y: 14
            width: 20; height: 20
            kind: root.urgency >= 2 ? "triangle" : root.urgency === 0 ? "circle" : "square"
            fill: Theme.onColor(root.tone)
        }
    }
    Geo {
        visible: Theme.cyber
        x: 16; y: 16
        width: 18; height: 16
        kind: "hex"
        fill: Theme.alpha(root.tone, 0.2)
        stroke: root.tone
        strokeWidth: 1.5
    }

    Image {
        id: pic
        anchors.right: parent.right
        anchors.rightMargin: 34
        y: 12
        width: 48; height: 48
        source: root.n ? (root.n.image || (root.n.appIcon ? Quickshell.iconPath(root.n.appIcon, true) : "")) : ""
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready && !root.compact
    }

    Column {
        id: col
        x: 56; y: 12
        width: parent.width - x - (pic.visible ? 100 : 40)
        spacing: 3
        Txt {
            text: root.n ? (root.n.appName || "App") : ""
            caps: true
            font.pixelSize: Theme.size.xs
            weight: Font.Bold
            color: Theme.inkSoft
            width: parent.width
        }
        Txt {
            text: root.n ? root.n.summary : ""
            weight: Font.Bold
            font.pixelSize: Theme.size.md
            width: parent.width
        }
        Txt {
            text: root.n ? root.n.body : ""
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            maximumLineCount: root.compact ? 1 : 3
            color: Theme.inkSoft
            font.pixelSize: Theme.size.sm
            width: parent.width
            visible: text !== ""
        }
        Row {
            spacing: 8
            visible: !root.compact && !!root.n && !!root.n.actions && root.n.actions.length > 0
            Repeater {
                model: root.n && root.n.actions ? root.n.actions : []
                Rectangle {
                    required property var modelData
                    height: 26
                    width: at.implicitWidth + 16
                    color: Theme.surfaceAlt
                    border.color: Theme.outline; border.width: 2
                    Txt { id: at; anchors.centerIn: parent; text: modelData.text; font.pixelSize: Theme.size.xs; weight: Font.Bold }
                    MouseArea { anchors.fill: parent; onClicked: modelData.invoke() }
                }
            }
        }
    }

    Item {
        width: 28; height: 28
        anchors.right: parent.right
        anchors.rightMargin: 4
        y: 4
        Glyph { anchors.centerIn: parent; name: "close"; size: 14 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.dismissed() }
    }
}
