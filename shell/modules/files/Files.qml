import QtQuick
import Quickshell
import qs.config
import qs.services

// Roamsa Files as a normal window (Super+E). `roamsa-files [PATH]` opens it
// at a folder through IPC.
FloatingWindow {
    id: win
    title: "Roamsa Files"
    visible: Panels.files
    implicitWidth: 1240
    implicitHeight: 780
    minimumSize: Qt.size(860, 560)
    color: Theme.bg
    onClosed: Panels.files = false
    onVisibleChanged: if (!visible) Panels.files = false; else Fs.refreshThumbs()

    FilesContent {
        id: content
        anchors.fill: parent
        Connections {
            target: Panels
            function onFilesPathChanged() { if (Panels.filesPath) { content.go(Panels.filesPath); Panels.filesPath = "" } }
        }
    }
}
