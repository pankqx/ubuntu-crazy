import QtQuick
import Quickshell
import qs.config

FloatingWindow {
    title: "Roamsa Studio"
    visible: Panels.studio
    implicitWidth: 1100
    implicitHeight: 780
    minimumSize: Qt.size(980, 700)
    color: Theme.bg
    onClosed: Panels.studio = false
    onVisibleChanged: if (!visible) Panels.studio = false

    StudioContent { anchors.fill: parent }
}
