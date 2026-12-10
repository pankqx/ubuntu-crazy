import QtQuick
import qs.config
import qs.components
import qs.services

// One line of the Sentinel conversation. Answers render Markdown; every
// short code block gets a RUN chip that goes through the command crafter
// (so it is shown, risk-rated and only run after you approve it).
Item {
    id: root
    property string role: "assistant"
    property string content: ""
    property string brain: "fast"
    property var blocks: []
    property bool thinking: false
    height: col.height

    readonly property bool mine: role === "user"
    readonly property color tag: role === "error" ? Theme.danger : mine ? Theme.p.c2 : Theme.hero

    Rectangle { width: 2; height: col.height; color: root.tag; opacity: root.mine ? 0.5 : 0.9 }

    Column {
        id: col
        x: 14
        width: root.width - 14
        spacing: 6
        Txt {
            text: (root.mine ? "PANKAJ" : root.role === "error" ? "SENTINEL // FAULT" : "SENTINEL // " + root.brain.toUpperCase()) + " >"
            numeric: true; font.pixelSize: 10; weight: Font.Bold; color: root.tag
        }
        Txt {
            visible: root.thinking
            text: "reasoning…"
            numeric: true; font.pixelSize: 13; color: Theme.inkSoft
            SequentialAnimation on opacity { running: root.thinking; loops: Animation.Infinite; NumberAnimation { to: 0.3; duration: 500 } NumberAnimation { to: 1; duration: 500 } }
        }
        Text {
            visible: !root.thinking
            width: parent.width
            text: root.content
            textFormat: root.mine ? Text.PlainText : Text.MarkdownText
            wrapMode: Text.Wrap
            color: root.role === "error" ? Theme.danger : root.mine ? Theme.inkSoft : Theme.ink
            linkColor: Theme.hero
            font.family: Theme.font
            font.pixelSize: 15
            renderType: Text.NativeRendering
            onLinkActivated: link => Launch.url(link)
        }
        Flow {
            width: parent.width
            spacing: 8
            visible: root.blocks.length > 0
            Repeater {
                model: root.blocks
                Item {
                    required property string modelData
                    width: chip.implicitWidth + 20; height: 26
                    ChamferRect { anchors.fill: parent; cut: 6; brackets: false; scanlines: false; glow: run.containsMouse; hot: run.containsMouse; fill: Theme.alpha(Theme.hero, 0.08) }
                    Txt {
                        id: chip
                        anchors.centerIn: parent
                        text: "RUN ▸ " + modelData.split("\n")[0].slice(0, 46) + (modelData.length > 46 ? "…" : "")
                        numeric: true; font.pixelSize: 11; color: Theme.hero
                    }
                    MouseArea {
                        id: run
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        // into the crafter card: rated locally, run only after you approve
                        onClicked: Ai.review(modelData)
                    }
                }
            }
        }
    }
}
