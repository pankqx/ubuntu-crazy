import QtQuick
import qs.config
import qs.components
import qs.services

// Studio › Sentinel: the local AI core's switches and its two brains.
Column {
    id: root
    spacing: 16
    property real stageWidth: 1000

    Row {
        spacing: 16
        Mascot { s: 84; mood: Ai.busy ? "thinking" : Ai.online ? "happy" : "sleepy"; load: Stats.cpu }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Txt { text: "Sentinel"; weight: Font.Black; font.pixelSize: Theme.size.xl }
            Txt { width: root.stageWidth - 120; text: "A local AI core. It talks only to models on this laptop, nothing goes to the internet. Super+X opens the console."; color: Theme.inkSoft; wrapMode: Text.Wrap; elide: Text.ElideNone }
        }
    }

    Repeater {
        model: [
            { label: "AI core on", note: "Console, explain, summarise, command crafter", key: "aiEnabled" },
            { label: "Ops feed on the HUD", note: "Sentinel checks the machine now and then and writes one line", key: "aiOpsFeed" }
        ]
        Item {
            required property var modelData
            width: Math.min(820, root.stageWidth); height: 58
            Island { anchors.fill: parent; lift: 0 }
            Column {
                x: 18; anchors.verticalCenter: parent.verticalCenter
                Txt { text: parent.parent.modelData.label; font.pixelSize: Theme.size.lg; weight: Font.Bold }
                Txt { text: parent.parent.modelData.note; font.pixelSize: Theme.size.sm; color: Theme.inkSoft }
            }
            Toggle {
                anchors.right: parent.right; anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                checked: Settings[parent.modelData.key]
                onToggled: c => Settings[parent.modelData.key] = c
            }
        }
    }
    Column {
        spacing: 6
        Txt { text: "Ops feed every " + Settings.aiOpsMinutes + " min"; weight: Font.Bold }
        Slider { width: 380; value: (Settings.aiOpsMinutes - 1) / 29; onMoved: v => Settings.aiOpsMinutes = 1 + Math.round(v * 29) }
    }

    Row {
        spacing: 18
        // ── fast brain ─────────────────────────────────────────────────────
        Item {
            width: Math.min(400, (root.stageWidth - 18) / 2); height: 236
            Island { anchors.fill: parent; lift: 0 }
            Column {
                x: 18; y: 16; width: parent.width - 36
                spacing: 8
                Row {
                    spacing: 8
                    Rectangle { width: 10; height: 10; anchors.verticalCenter: parent.verticalCenter; color: Ai.online ? Theme.ok : Theme.danger }
                    Txt { text: "FAST BRAIN // OLLAMA"; caps: true; weight: Font.Bold }
                }
                Txt { text: Ai.online ? "Using " + Ai.model : "Not reachable. Install Ollama, then: ollama pull qwen2.5:3b"; width: parent.width; wrapMode: Text.Wrap; elide: Text.ElideNone; color: Theme.inkSoft; font.pixelSize: Theme.size.sm }
                Txt { text: "MODEL"; caps: true; font.pixelSize: Theme.size.xs; color: Theme.inkSoft }
                Flow {
                    width: parent.width
                    spacing: 6
                    Repeater {
                        model: [""].concat(Ai.models)
                        TButton {
                            required property string modelData
                            text: modelData === "" ? "Auto" : modelData
                            fontSize: 11
                            active: Settings.aiFastModel === modelData
                            onClicked: { Settings.aiFastModel = modelData; Ai.refresh() }
                        }
                    }
                }
                Field {
                    width: parent.width; height: 44
                    icon: "net"
                    placeholder: "http://127.0.0.1:11434"
                    Component.onCompleted: text = Settings.aiFastUrl
                    onAccepted: { Settings.aiFastUrl = text.trim() || "http://127.0.0.1:11434"; Ai.refresh() }
                }
            }
        }
        // ── deep brain ─────────────────────────────────────────────────────
        Item {
            width: Math.min(400, (root.stageWidth - 18) / 2); height: 236
            Island { anchors.fill: parent; lift: 0; accent: Theme.p.c2 }
            Column {
                x: 18; y: 16; width: parent.width - 36
                spacing: 8
                Row {
                    spacing: 8
                    Rectangle { width: 10; height: 10; anchors.verticalCenter: parent.verticalCenter; color: Ai.deepOnline ? Theme.ok : Ai.deepStarting ? Theme.warn : Theme.inkFaint }
                    Txt { text: "DEEP BRAIN // QWEN3.6 35B"; caps: true; weight: Font.Bold }
                }
                Txt {
                    width: parent.width; wrapMode: Text.Wrap; elide: Text.ElideNone; color: Theme.inkSoft; font.pixelSize: Theme.size.sm
                    text: Ai.deepOnline ? "Online: " + Ai.deepModel + ". Uses about 13 GB of RAM while awake."
                        : "A 35B mixture-of-experts model: experts in RAM, the rest on the GTX 1650. Smarter, slower (about 8 to 15 words a second). Sleeps until you wake it."
                }
                Row {
                    spacing: 10
                    TButton { text: Ai.deepOnline ? "Stop" : Ai.deepStarting ? "Loading…" : "Wake"; icon: "power"; fontSize: 12; onClicked: Ai.deepOnline ? Ai.deepStop() : Ai.deepStart() }
                    TButton { text: "Copy setup command"; icon: "terminal"; fontSize: 12; onClicked: Launch.copy("roamsa-deep setup") }
                }
                Txt { text: "First time: run  roamsa-deep setup  in a terminal (downloads ~13 GB once)."; width: parent.width; wrapMode: Text.Wrap; elide: Text.ElideNone; numeric: true; font.pixelSize: 11; color: Theme.inkSoft }
            }
        }
    }
}
