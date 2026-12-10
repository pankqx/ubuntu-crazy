import QtQuick
import qs.config

// A big printed text field.
Rectangle {
    id: root
    property alias text: input.text
    property alias input: input
    property string placeholder: "Type…"
    property string icon: "search"
    signal accepted()
    signal keyPressed(var event)

    implicitHeight: 56
    implicitWidth: 400
    color: Theme.surface
    border.color: input.activeFocus ? Theme.hero : Theme.outline
    border.width: Theme.stroke + (input.activeFocus ? 1 : 0)
    Behavior on border.color { ColorAnimation { duration: Theme.fast } }

    Glyph {
        id: ico
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: 24
    }
    TextInput {
        id: input
        anchors.left: ico.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.ink
        selectionColor: Theme.yellow
        selectedTextColor: Theme.outline
        font.family: Theme.font
        font.pixelSize: Theme.size.lg + 2
        font.weight: Font.Medium
        clip: true
        onAccepted: root.accepted()
        Keys.onPressed: e => root.keyPressed(e)

        Text {
            visible: input.text === ""
            text: root.placeholder
            color: Theme.inkFaint
            font: input.font
        }
    }
    // blinking square caret marker on the right edge, purely decorative
    Rectangle {
        width: 10; height: 10
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.red
        visible: input.activeFocus && input.text === ""
        SequentialAnimation on opacity {
            running: input.activeFocus
            loops: Animation.Infinite
            NumberAnimation { to: 0; duration: 500 }
            NumberAnimation { to: 1; duration: 500 }
        }
    }
}
