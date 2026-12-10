import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// The dock window is taller than the dock so the hover wave and name tags
// have room; only the dock itself takes clicks.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData
        anchors { bottom: true }
        implicitWidth: content.implicitWidth + 60
        implicitHeight: 170
        exclusiveZone: Settings.dockAutohide ? 0 : 98
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "roamsa-dock"

        property bool hovered: hover.hovered || strip.containsMouse
        readonly property bool hidden: Settings.dockAutohide && !hovered && Panels.open === ""

        DockContent {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: win.hidden ? -content.height + 10 : 0
            Behavior on anchors.bottomMargin { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce } }
            HoverHandler { id: hover }
        }
        // a thin strip along the bottom edge that wakes a hidden dock
        MouseArea {
            id: strip
            anchors.bottom: parent.bottom
            width: parent.width
            height: 6
            hoverEnabled: true
            visible: Settings.dockAutohide
        }

        mask: Region {
            item: win.hidden ? strip : content.island
        }
    }
}
