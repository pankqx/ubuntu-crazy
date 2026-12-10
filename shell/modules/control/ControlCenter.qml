import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services

PanelWindow {
    id: win
    readonly property bool shown: Panels.isOpen("control")
    screen: Screens.focused
    visible: shown || linger.running
    onShownChanged: if (!shown) linger.restart()
    Timer { id: linger; interval: Theme.med }

    anchors { top: true; right: true }
    margins { top: Theme.barHeight + 12; right: Settings.gaps }
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "roamsa-control"
    WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    ControlContent {
        id: content
        anchors.fill: parent
        open: win.shown
        onCloseRequested: Panels.close()
        focus: true
        Keys.onEscapePressed: Panels.close()
    }

    // click anywhere else to close
    HyprlandFocusGrab {
        active: win.shown
        windows: [win]
        onCleared: Panels.autoClose("control")
    }
}
