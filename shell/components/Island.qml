import QtQuick
import qs.config

// The signature Roamsa surface: a flat panel with a thick ink outline and a
// hard, un-blurred offset shadow — like a printed block or a toy brick.
// Children go inside `content` and sit above the shadow.
Item {
    id: root

    property color color: Theme.surface
    property color outlineColor: Theme.outline
    property int outline: Theme.stroke
    property int lift: Theme.lift
    property int radius: Theme.radius
    property bool pressed: false
    property bool hovered: false
    // how far the panel sinks into its shadow when pressed (toy-button feel)
    readonly property int sink: pressed ? lift : (hovered ? -1 : 0)
    default property alias content: face.data
    property alias face: face

    implicitWidth: 120
    implicitHeight: 48

    Rectangle {
        id: shadowBlock
        x: root.lift
        y: root.lift
        width: root.width - root.lift
        height: root.height - root.lift
        radius: root.radius
        color: Theme.shadow
        visible: root.lift > 0
    }

    Rectangle {
        id: face
        x: Math.max(0, root.sink)
        y: Math.max(0, root.sink)
        width: root.width - root.lift
        height: root.height - root.lift
        radius: root.radius
        color: root.color
        border.color: root.outlineColor
        border.width: root.outline
        antialiasing: true
        transform: Translate { y: root.sink < 0 ? root.sink : 0 }

        Behavior on x { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
        Behavior on color { ColorAnimation { duration: Theme.med } }
    }
}
