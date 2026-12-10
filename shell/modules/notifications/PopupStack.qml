import QtQuick
import qs.config
import qs.components
import qs.services

// Toasts slide in from the right with a bounce, wait, then fly out.
// Hovering a toast pauses its timer. Critical ones stay until dismissed.
Column {
    id: root
    spacing: 12
    width: 400

    Repeater {
        model: Notifs.popupModel
        Item {
            id: wrap
            required property var modelData
            required property int index
            width: root.width
            height: card.implicitHeight
            readonly property bool critical: (modelData.urgency ?? 1) >= 2

            NotifCard {
                id: card
                width: parent.width
                n: wrap.modelData
                x: wrap.entered ? 0 : root.width + 40
                rotation: wrap.entered ? 0 : 6
                Behavior on x { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
                Behavior on rotation { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
                onDismissed: Notifs.dismiss(wrap.modelData)
            }
            property bool entered: false
            Component.onCompleted: entered = true

            // countdown strip along the bottom edge
            Rectangle {
                visible: !wrap.critical
                x: card.x + 44; y: card.height - card.lift - 5
                height: 5
                width: (card.width - card.lift - 44) * (1 - life.elapsed)
                color: Theme.ink
                opacity: 0.6
            }
            QtObject {
                id: life
                property real elapsed: 0
            }
            NumberAnimation {
                id: timer
                target: life; property: "elapsed"; from: 0; to: 1
                duration: 6500
                running: !wrap.critical
                paused: hover.hovered
                onFinished: Notifs.hidePopup(wrap.modelData)
            }
            HoverHandler { id: hover }
        }
    }
}
