pragma Singleton
import QtQuick
QtObject {
    property int focusedId: 2
    property var workspaces: [
        { id: 1, focused: false, occupied: true, windows: 2, urgent: false },
        { id: 2, focused: true, occupied: true, windows: 1, urgent: false },
        { id: 3, focused: false, occupied: true, windows: 3, urgent: false },
        { id: 4, focused: false, occupied: false, windows: 0, urgent: false },
        { id: 5, focused: false, occupied: false, windows: 0, urgent: true },
        { id: 6, focused: false, occupied: false, windows: 0, urgent: false }
    ]
    property string activeTitle: "roamsa — shell/modules/bar/BarContent.qml — Visual Studio Code"
    property string activeAppId: "code"
    property var running: [
        { appId: "code", windows: [1], focused: true },
        { appId: "firefox", windows: [1, 2], focused: false },
        { appId: "kitty", windows: [1], focused: false },
        { appId: "spotify", windows: [1], focused: false }
    ]
    function goTo(id) { focusedId = id }
    function next() {}
    function prev() {}
    function exit() {}
    function dispatch(a, b) {}
    function setAnimationSpeed(l) {}
}
