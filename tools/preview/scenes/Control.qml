import QtQuick
import qs.config
import qs.modules.wallpaper
import qs.modules.bar
import qs.modules.control
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; animated: false; style: Theme.cyber ? "hexradar" : "bloom" }
    BarContent { anchors.left: parent.left; anchors.right: parent.right }
    ControlContent { anchors.right: parent.right; anchors.rightMargin: 10; y: 66 }
}
