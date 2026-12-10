import QtQuick
import qs.config

// Inline rename: selects the name without its extension, Enter keeps it,
// Esc or clicking away cancels.
Rectangle {
    id: root
    property string name: ""
    property bool active: false
    signal done(string text)
    signal cancelled()
    height: 28
    color: Theme.surfaceSunk
    border.color: Theme.hero
    border.width: Theme.cyber ? 1 : 2

    onActiveChanged: if (active) {
        input.text = name
        input.forceActiveFocus()
        const dot = name.lastIndexOf(".")
        input.select(0, dot > 0 ? dot : name.length)
    }
    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 6; anchors.rightMargin: 6
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.ink
        selectionColor: Theme.hero
        selectedTextColor: Theme.bg
        font.family: Theme.font
        font.pixelSize: 13
        clip: true
        onAccepted: root.done(text)
        Keys.onEscapePressed: root.cancelled()
        onActiveFocusChanged: if (!activeFocus && root.active) root.cancelled()
    }
}
