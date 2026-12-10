import QtQuick
import qs.config
import qs.modules.bar
import qs.modules.dock
import qs.modules.wallpaper
import qs.modules.widgets
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; animated: false }
    DesktopClock { x: 48; y: 1080 - 300 - 150 }
    BarContent { anchors.left: parent.left; anchors.right: parent.right; y: 0 }
    DockContent { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; hoverX: 290 }
}
