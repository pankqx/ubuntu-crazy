import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: win
    readonly property bool shown: Panels.osd !== ""
    screen: Screens.focused
    visible: shown || linger.running
    onShownChanged: if (!shown) linger.restart()
    Timer { id: linger; interval: Theme.med }

    anchors { bottom: true }
    margins { bottom: 150 }
    implicitWidth: 440
    implicitHeight: 110
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "roamsa-osd"
    mask: Region {}     // never steals clicks

    // remember the last kind so the fade-out keeps the right icon
    property string lastKind: "volume"
    Connections {
        target: Panels
        function onOsdChanged() { if (Panels.osd !== "") win.lastKind = Panels.osd }
    }

    OsdContent {
        anchors.centerIn: parent
        kind: win.lastKind
        value: Panels.osdValue
        shown: win.shown
    }
}
