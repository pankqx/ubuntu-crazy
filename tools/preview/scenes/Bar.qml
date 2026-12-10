import QtQuick
import qs.config
import qs.modules.bar
Rectangle {
    width: 1920; height: 140
    color: Theme.bg
    BarContent { anchors.left: parent.left; anchors.right: parent.right; y: 0 }
}
