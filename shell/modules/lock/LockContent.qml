import QtQuick
import qs.config

// The lock screen in the active skin: Bauhaus (a card with a parade of
// shapes) or OVERCLOCK (an access terminal). Same API for Lock.qml.
Item {
    id: root
    property bool busy: false
    property string message: ""
    property bool unlocking: false
    signal submit(string password)

    readonly property Item active: Theme.cyber ? cyber : bauhaus
    function shake() { root.active.shake() }
    function focusInput() { root.active.focusInput() }

    LockBauhaus {
        id: bauhaus
        anchors.fill: parent
        visible: !Theme.cyber
        busy: root.busy; message: root.message; unlocking: root.unlocking
        onSubmit: pw => root.submit(pw)
    }
    LockCyber {
        id: cyber
        anchors.fill: parent
        visible: Theme.cyber
        busy: root.busy; message: root.message; unlocking: root.unlocking
        onSubmit: pw => root.submit(pw)
    }
}
