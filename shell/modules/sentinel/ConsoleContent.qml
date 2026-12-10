import QtQuick
import Quickshell
import qs.config
import qs.components
import qs.services

// SENTINEL console (Super+X). Talk to the local AI core, explain things,
// summarise files and craft terminal commands that only run when you say so.
//   /cmd <task>     craft a command        /explain <thing>   explain it
//   /sum <path>     summarise a file       /deep              fast ⇄ deep brain
//   /clear          new conversation
Item {
    id: root
    property bool open: true
    signal closeRequested()

    function submit(text) {
        const t = text.trim()
        if (!t) return
        const word = t.split(/\s+/)[0].toLowerCase()
        const rest = t.slice(word.length).trim()
        if (word === "/cmd" || word === "$") Ai.craftCommand(rest)
        else if (word === "/explain") Ai.explain(rest)
        else if (word === "/sum") Ai.summarize(rest.replace(/^~/, Quickshell.env("HOME")))
        else if (word === "/deep") Ai.useDeep = !Ai.useDeep
        else if (word === "/clear") Ai.clear()
        else Ai.send(t)
        field.text = ""
    }
    onOpenChanged: if (open) { field.input.forceActiveFocus(); Ai.refresh() }

    // pull every ```fenced``` block out of an answer, for the RUN chips
    function codeBlocks(md) {
        const out = []
        const re = /```[a-zA-Z]*\n([\s\S]*?)```/g
        let m
        while ((m = re.exec(md)) !== null) {
            const c = m[1].trim()
            if (c && c.split("\n").length <= 6) out.push(c)
        }
        return out
    }

    // ── backdrop: dimmed, with a faint targeting grid ───────────────────────
    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.bg, 0.9)
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        MouseArea { anchors.fill: parent; onClicked: root.closeRequested() }
        Canvas {
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const c = getContext("2d"); c.reset()
                c.strokeStyle = Theme.alpha(Theme.hero, 0.05); c.lineWidth = 1
                for (let x = 0; x < width; x += 80) { c.beginPath(); c.moveTo(x, 0); c.lineTo(x, height); c.stroke() }
                for (let y = 0; y < height; y += 80) { c.beginPath(); c.moveTo(0, y); c.lineTo(width, y); c.stroke() }
            }
        }
    }

    Item {
        id: panel
        width: Math.min(1180, root.width - 100)
        height: Math.min(760, root.height - 120)
        anchors.centerIn: parent
        scale: root.open ? 1 : 0.94
        opacity: root.open ? 1 : 0
        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        MouseArea { anchors.fill: parent }

        ChamferRect { anchors.fill: parent; fill: Theme.alpha(Theme.surface, 0.96); cut: 22 }

        // ── left: the core and its brains ──────────────────────────────────
        Item {
            id: side
            x: 24; y: 24
            width: 270
            height: parent.height - 48

            Txt { text: "SENTINEL"; font.family: Theme.display; font.pixelSize: 30; weight: Font.Bold; font.letterSpacing: 6; color: Theme.hero }
            Txt { y: 38; text: "LOCAL AI CORE // NO CLOUD"; numeric: true; font.pixelSize: 10; color: Theme.inkSoft }

            Mascot {
                id: core
                y: 66
                anchors.horizontalCenter: parent.horizontalCenter
                s: 200
                mood: Ai.thinking || Ai.streaming ? "thinking" : !Ai.online ? "sleepy"
                    : (Ai.craft && Ai.craft.risk === "dangerous") ? "surprised" : "idle"
                load: Stats.cpu
            }

            Column {
                y: 286
                width: parent.width
                spacing: 8

                // fast brain
                Item {
                    width: parent.width; height: 46
                    ChamferRect { anchors.fill: parent; cut: 8; brackets: false; fill: Theme.alpha(Theme.bg, 0.6); hot: !Ai.useDeep }
                    Rectangle { x: 12; y: 12; width: 8; height: 8; color: Ai.online ? Theme.ok : Theme.danger }
                    Txt { x: 28; y: 6; text: "FAST BRAIN"; caps: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.ink }
                    Txt { x: 28; y: 24; text: Ai.online ? Ai.model : "ollama not running"; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: parent.width - 40 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ai.useDeep = false }
                }
                // deep brain
                Item {
                    width: parent.width; height: 64
                    ChamferRect { anchors.fill: parent; cut: 8; brackets: false; fill: Theme.alpha(Theme.bg, 0.6); hot: Ai.useDeep; accent: Theme.p.c2 }
                    Rectangle { x: 12; y: 12; width: 8; height: 8; color: Ai.deepOnline ? Theme.ok : Ai.deepStarting ? Theme.warn : Theme.inkFaint
                        SequentialAnimation on opacity { running: Ai.deepStarting; loops: Animation.Infinite; NumberAnimation { to: 0.2; duration: 400 } NumberAnimation { to: 1; duration: 400 } }
                    }
                    Txt { x: 28; y: 6; text: "DEEP BRAIN // 35B"; caps: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.ink }
                    Txt { x: 28; y: 24; text: Ai.deepOnline ? Ai.deepModel : Ai.deepStarting ? "loading into RAM…" : "asleep // saves 13 GB RAM"; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; width: parent.width - 40 }
                    Txt {
                        x: 28; y: 42
                        text: Ai.deepOnline ? "[ STOP ]" : Ai.deepStarting ? "" : "[ WAKE ]"
                        numeric: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.p.c2
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ai.deepOnline ? Ai.deepStop() : Ai.deepStart() }
                    }
                    MouseArea { x: 0; width: parent.width; height: 40; cursorShape: Qt.PointingHandCursor; onClicked: Ai.useDeep = true }
                }
                Txt {
                    width: parent.width
                    text: Ai.useDeep ? (Ai.deepOnline ? "Answering with the deep brain: slower, much smarter." : "Deep brain chosen but asleep: wake it, or answers fall back to fast.")
                                     : "Answering with the fast brain."
                    wrapMode: Text.WordWrap; font.pixelSize: 11; color: Theme.inkSoft
                }
            }

            // quick asks
            Column {
                anchors.bottom: parent.bottom
                width: parent.width
                spacing: 4
                Txt { text: "QUICK ASK"; caps: true; font.pixelSize: 10; color: Theme.inkSoft }
                Repeater {
                    model: [
                        ["Why is my laptop slow right now?", ""],
                        ["What is using my memory?", ""],
                        ["Is anything wrong in the logs?", ""],
                        ["/cmd show the 10 biggest folders in my home", "cmd"]
                    ]
                    Item {
                        required property var modelData
                        width: parent.width; height: 24
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: (parent.modelData[1] ? "$ " : "› ") + parent.modelData[0].replace("/cmd ", "")
                            font.pixelSize: 12
                            color: qa.containsMouse ? Theme.hero : Theme.ink
                            width: parent.width
                        }
                        MouseArea { id: qa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.submit(parent.modelData[0]) }
                    }
                }
            }
        }

        Rectangle { x: side.x + side.width + 22; y: 24; width: 1; height: parent.height - 48; color: Theme.line }

        // ── right: transcript, crafter, input ──────────────────────────────
        Item {
            id: main
            x: side.x + side.width + 44
            y: 24
            width: parent.width - x - 24
            height: parent.height - 48

            Row {
                id: head
                spacing: 10
                Txt { text: "CONSOLE"; caps: true; font.pixelSize: 12; weight: Font.Bold; color: Theme.hero }
                Txt { text: "// " + (Ai.thinking ? "THINKING" : Ai.streaming ? "RECEIVING" : "READY"); numeric: true; font.pixelSize: 12; color: Theme.inkSoft }
            }
            Txt {
                anchors.right: parent.right
                text: "ESC CLOSE   CTRL+L CLEAR   /cmd /explain /sum /deep"
                numeric: true; font.pixelSize: 10; color: Theme.inkFaint
            }

            Flickable {
                id: scroll
                y: 30
                width: parent.width
                height: parent.height - 30 - crafter.height - inputBox.height - 24
                clip: true
                contentHeight: log.height
                boundsBehavior: Flickable.StopAtBounds
                onContentHeightChanged: if (contentHeight > height) contentY = contentHeight - height

                Column {
                    id: log
                    width: scroll.width
                    spacing: 14

                    // empty state
                    Txt {
                        visible: Ai.messages.length === 0 && !Ai.streaming
                        width: parent.width
                        topPadding: 40
                        text: Ai.briefing || (Settings.aiEnabled ? "Ask me anything about this machine, or anything at all. Everything stays on this laptop."
                                                                 : "The AI core is off. Turn it on in Studio > Skin.")
                        wrapMode: Text.WordWrap; font.pixelSize: 16; color: Theme.inkSoft
                    }

                    Repeater {
                        model: Ai.messages
                        delegate: Message {
                            required property var modelData
                            width: log.width
                            role: modelData.role
                            content: modelData.content
                            brain: modelData.brain
                            blocks: modelData.role === "assistant" ? root.codeBlocks(modelData.content) : []
                        }
                    }
                    Message {
                        visible: Ai.streaming
                        width: log.width
                        role: "assistant"
                        brain: Ai.liveBrain
                        content: Ai.live + (Ai.thinking ? "" : " ▍")
                        thinking: Ai.thinking && Ai.live.length === 0
                    }
                }
            }

            // ── command crafter card ───────────────────────────────────────
            Item {
                id: crafter
                anchors.bottom: inputBox.top
                anchors.bottomMargin: 12
                width: parent.width
                height: Ai.craft ? 148 : 0
                visible: height > 0
                clip: true
                Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }

                readonly property string risk: Ai.craft ? Ai.craft.risk : "safe"
                readonly property color riskColor: risk === "dangerous" ? Theme.danger : risk === "careful" ? Theme.warn : Theme.ok
                property bool armed: false
                Timer { id: disarm; interval: 4000; onTriggered: crafter.armed = false }

                ChamferRect { anchors.fill: parent; cut: 12; accent: crafter.riskColor; hot: crafter.risk === "dangerous"; fill: Theme.alpha(Theme.bg, 0.8) }
                Txt { x: 16; y: 10; text: "COMMAND CRAFTER // " + (Ai.craft ? Ai.craft.request : ""); caps: true; font.pixelSize: 11; weight: Font.Bold; color: Theme.hero; width: parent.width - 140 }
                Rectangle {
                    anchors.right: parent.right; anchors.rightMargin: 16; y: 8
                    width: riskTxt.implicitWidth + 16; height: 20
                    color: Theme.alpha(crafter.riskColor, 0.18); border.color: crafter.riskColor; border.width: 1
                    Txt { id: riskTxt; anchors.centerIn: parent; text: Ai.craft && Ai.craft.pending ? "WRITING…" : crafter.risk.toUpperCase(); numeric: true; font.pixelSize: 10; weight: Font.Bold; color: crafter.riskColor }
                }
                Rectangle {
                    x: 16; y: 36
                    width: parent.width - 32; height: 40
                    color: Theme.surfaceSunk
                    border.color: Theme.line
                    Txt {
                        x: 12; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 24
                        text: Ai.craft ? (Ai.craft.pending ? "…" : ("$ " + (Ai.craft.command || "(no safe one-liner)"))) : ""
                        numeric: true; font.pixelSize: 14; color: Theme.ink
                        textFormat: Text.PlainText
                    }
                }
                Txt { x: 16; y: 84; width: parent.width - 32; text: Ai.craft ? Ai.craft.why : ""; font.pixelSize: 12; color: Theme.inkSoft }
                Row {
                    x: 16; y: 106
                    spacing: 10
                    visible: Ai.craft && !Ai.craft.pending
                    TButton {
                        visible: Ai.craft && Ai.craft.command !== ""
                        text: crafter.risk === "dangerous" && !crafter.armed ? "Arm" : "Run in terminal"
                        icon: "terminal"
                        fontSize: 12
                        accent: crafter.riskColor
                        onClicked: {
                            if (crafter.risk === "dangerous" && !crafter.armed) { crafter.armed = true; disarm.restart(); return }
                            crafter.armed = false
                            Ai.approveCraft()
                        }
                    }
                    TButton { visible: Ai.craft && Ai.craft.command !== ""; text: "Copy"; fontSize: 12; onClicked: Launch.copy(Ai.craft.command) }
                    TButton { text: "Dismiss"; fontSize: 12; onClicked: Ai.dismissCraft() }
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: crafter.armed
                        text: "ARMED. Press again within 4 s to run."
                        numeric: true; font.pixelSize: 11; color: Theme.danger
                    }
                }
            }

            // ── input ──────────────────────────────────────────────────────
            Field {
                id: inputBox
                anchors.bottom: parent.bottom
                width: parent.width
                icon: "sparkle"
                placeholder: Ai.streaming ? "Receiving… (Esc stops)" : "Ask Sentinel…"
                onAccepted: root.submit(text)
                onKeyPressed: e => {
                    if (e.key === Qt.Key_Escape) { if (Ai.streaming) Ai.stop(); else root.closeRequested(); e.accepted = true }
                    else if (e.key === Qt.Key_L && (e.modifiers & Qt.ControlModifier)) { Ai.clear(); e.accepted = true }
                }
            }
        }
    }
    property alias field: inputBox
}
