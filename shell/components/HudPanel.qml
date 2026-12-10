import QtQuick
import qs.config

// One instrument on the OVERCLOCK HUD: a chamfered glass panel with a coded
// header ("03 // CPU.CORES") and a status note on the right.
Item {
    id: root
    property string code: "00"
    property string title: "PANEL"
    property string note: ""
    property color accent: Theme.hero
    property bool alert: false
    default property alias content: body.data
    readonly property real bodyHeight: body.height

    ChamferRect {
        anchors.fill: parent
        fill: Theme.alpha(Theme.bg, 0.72)
        stroke: root.alert ? Theme.danger : Theme.alpha(root.accent, 0.45)
        accent: root.alert ? Theme.danger : root.accent
        hot: root.alert
        cut: 14
    }

    // header
    Row {
        x: 16; y: 10
        spacing: 8
        Rectangle { width: 6; height: 6; y: 5; color: root.alert ? Theme.danger : root.accent
            SequentialAnimation on opacity {
                running: root.alert; loops: Animation.Infinite
                NumberAnimation { to: 0.2; duration: 300 } NumberAnimation { to: 1; duration: 300 }
            }
        }
        Txt { text: root.code + " //"; numeric: true; font.pixelSize: 11; color: Theme.inkSoft }
        Txt { text: root.title; caps: true; font.pixelSize: 11; weight: Font.Bold; color: root.alert ? Theme.danger : root.accent }
    }
    Txt {
        anchors.right: parent.right; anchors.rightMargin: 16
        y: 10
        text: root.note
        numeric: true
        font.pixelSize: 11
        color: Theme.inkSoft
        width: Math.min(implicitWidth, root.width * 0.55)
        horizontalAlignment: Text.AlignRight
    }
    Rectangle { x: 16; y: 30; width: root.width - 32; height: 1; color: Theme.line }

    Item {
        id: body
        x: 16; y: 38
        width: root.width - 32
        height: root.height - 38 - 12
    }
}
