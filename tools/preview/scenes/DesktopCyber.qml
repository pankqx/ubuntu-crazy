import QtQuick
import qs.config
import qs.modules.bar
import qs.modules.dock
import qs.modules.wallpaper
import qs.modules.hud
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; animated: false }
    HudContent {
        x: 24; y: Theme.barHeight + 4 + Theme.gap
        width: parent.width - 48; height: parent.height - y - 24
        animated: false
    }
    BarContent { anchors.left: parent.left; anchors.right: parent.right; y: 0 }
    DockContent { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; hoverX: 290 }
}
