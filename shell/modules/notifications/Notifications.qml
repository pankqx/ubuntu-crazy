import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: win
    screen: Screens.focused
    visible: Notifs.popups.length > 0
    anchors { top: true; right: true }
    margins { top: Theme.barHeight + 12; right: Settings.gaps + 4 }
    implicitWidth: 440
    implicitHeight: Math.max(10, stack.implicitHeight + 20)
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "roamsa-notifications"

    PopupStack { id: stack; width: 420 }
    mask: Region { item: stack }
}
