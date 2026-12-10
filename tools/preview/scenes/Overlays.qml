import QtQuick
import qs.config
import qs.modules.wallpaper
import qs.modules.bar
import qs.modules.notifications
import qs.modules.osd
import qs.modules.power
Item {
    width: 1920; height: 1080
    Item {
        width: 1920; height: 540
        clip: true
        WallpaperArt { width: 1920; height: 1080; animated: false; style: Theme.cyber ? "circuit" : "orbit" }
        BarContent { anchors.left: parent.left; anchors.right: parent.right }
        PopupStack { anchors.right: parent.right; anchors.rightMargin: 14; y: 72 }
        OsdContent { anchors.horizontalCenter: parent.horizontalCenter; y: 400; value: 0.68 }
    }
    Item {
        y: 540; width: 1920; height: 540
        clip: true
        WallpaperArt { width: 1920; height: 1080; animated: false; style: Theme.cyber ? "reactor" : "grid" }
        PowerContent { anchors.fill: parent; armed: "reboot" }
    }
}
