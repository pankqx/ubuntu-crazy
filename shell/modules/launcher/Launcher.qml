import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: win
    readonly property bool shown: Panels.isOpen("launcher")
    screen: Screens.focused
    visible: shown || linger.running
    onShownChanged: if (!shown) linger.restart()
    Timer { id: linger; interval: Theme.med }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "roamsa-launcher"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    LauncherContent {
        anchors.fill: parent
        open: win.shown
        onCloseRequested: Panels.close()
    }
}
