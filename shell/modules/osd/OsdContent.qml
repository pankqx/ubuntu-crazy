import QtQuick
import qs.config
import qs.components

// Volume / brightness pop-up: a row of 16 squares that fill like an
// equaliser, with a big glyph and percentage.
Item {
    id: root
    property string kind: "volume"       // volume | mute | brightness
    property real value: 0.5
    property bool shown: true
    implicitWidth: 420
    implicitHeight: 96

    readonly property color tone: kind === "brightness" ? Theme.yellow : kind === "mute" ? Theme.inkFaint : Theme.red

    Island {
        anchors.fill: parent
        lift: 6
        y: root.shown ? 0 : 40
        opacity: root.shown ? 1 : 0
        Behavior on y { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }

        Rectangle {
            width: 76; height: parent.height
            color: root.tone
            border.color: Theme.outline; border.width: Theme.stroke
            Glyph {
                anchors.centerIn: parent
                name: root.kind === "brightness" ? "sun" : root.kind === "mute" ? "mute" : "volume"
                size: 34
                color: Theme.onColor(root.tone)
                accent: Theme.onColor(root.tone)
            }
        }
        Row {
            x: 92
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Repeater {
                model: 16
                Rectangle {
                    required property int index
                    readonly property bool lit: root.kind !== "mute" && (index + 0.5) / 16 <= root.value
                    width: 13
                    height: 14 + index * 1.6
                    anchors.bottom: parent.bottom
                    color: lit ? (index >= 13 ? Theme.red : index >= 10 ? Theme.yellow : Theme.blue) : Theme.surfaceAlt
                    border.color: Theme.outline
                    border.width: 2
                    scale: lit ? 1 : 0.85
                    Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                    Behavior on color { ColorAnimation { duration: 80 } }
                }
            }
        }
        Txt {
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: root.kind === "mute" ? "MUTE" : Math.round(root.value * 100)
            numeric: true
            weight: Font.Black
            font.pixelSize: Theme.size.xl
        }
    }
}
