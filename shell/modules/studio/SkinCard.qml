import QtQuick
import qs.config
import qs.components

// A big card that switches the whole OS between its two skins.
Item {
    id: root
    property string skin: "overclock"
    readonly property bool current: Settings.skin === skin || (skin === "overclock" && Theme.cyber)
    readonly property bool neon: skin === "overclock"
    implicitWidth: 470
    implicitHeight: 300

    // the card is always drawn in its own skin, whatever is active now
    Rectangle {
        anchors.fill: parent
        color: root.neon ? "#03060A" : "#F1EFEA"
        border.color: root.current ? (root.neon ? "#00E5FF" : "#121212") : Qt.rgba(0.5, 0.5, 0.5, 0.4)
        border.width: root.current ? 3 : 1
        clip: true

        // OVERCLOCK artwork: radar rings, hex core, scan text
        Item {
            visible: root.neon
            anchors.fill: parent
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    readonly property real d: 70 + index * 60
                    x: 330 - d / 2; y: 120 - d / 2; width: d; height: d; radius: d / 2
                    color: "transparent"; border.color: Qt.rgba(0, 0.9, 1, 0.35 - index * 0.06); border.width: index === 0 ? 2 : 1
                }
            }
            Geo { x: 300; y: 94; width: 60; height: 52; kind: "hex"; fill: Qt.rgba(0, 0.9, 1, 0.2); stroke: "#00E5FF"; strokeWidth: 2 }
            Geo { x: 318; y: 110; width: 24; height: 20; kind: "hex"; fill: "#00E5FF" }
            Column {
                x: 24; y: 28; spacing: 6
                Repeater {
                    model: ["CPU  37%  ▮▮▮▮▯▯▯▯", "MEM  56%  ▮▮▮▮▮▯▯▯", "GPU  41%  ▮▮▮▯▯▯▯▯", "NET  2.3 MB/s"]
                    Text { required property string modelData; text: modelData; color: "#7397AC"; font.family: "JetBrains Mono"; font.pixelSize: 12 }
                }
            }
            Text { x: 24; y: 214; text: "OVERCLOCK"; color: "#00E5FF"; font.family: "Chakra Petch"; font.pixelSize: 40; font.weight: Font.Bold; font.letterSpacing: 6 }
            Text { x: 26; y: 262; text: "Sharp neon command deck · HUD · Sentinel AI"; color: "#DCF9FF"; font.family: "Chakra Petch"; font.pixelSize: 14 }
        }
        // Bauhaus artwork: the three shapes
        Item {
            visible: !root.neon
            anchors.fill: parent
            Rectangle { x: 270; y: 30; width: 150; height: 150; radius: 75; color: "#E5322D"; border.color: "#121212"; border.width: 4 }
            Rectangle { x: 340; y: 110; width: 110; height: 110; color: "#F7C21B"; border.color: "#121212"; border.width: 4 }
            Geo { x: 250; y: 120; width: 110; height: 96; kind: "triangle"; fill: "#1E4FD6"; stroke: "#121212"; strokeWidth: 4 }
            Text { x: 24; y: 214; text: "BAUHAUS"; color: "#121212"; font.family: "Bungee"; font.pixelSize: 40 }
            Text { x: 26; y: 262; text: "Flat printed shapes · playful · bouncy"; color: "#55544F"; font.family: "Jost"; font.pixelSize: 15 }
        }
        Rectangle {
            visible: root.current
            anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 14
            width: 92; height: 26
            color: root.neon ? "#00E5FF" : "#121212"
            Text { anchors.centerIn: parent; text: "ACTIVE"; color: root.neon ? "#03060A" : "#F1EFEA"; font.family: "JetBrains Mono"; font.pixelSize: 12; font.weight: Font.Bold }
        }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Settings.skin = root.skin }
}
