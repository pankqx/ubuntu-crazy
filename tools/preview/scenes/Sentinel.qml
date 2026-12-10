import QtQuick
import qs.config
import qs.modules.wallpaper
import qs.modules.sentinel
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; animated: false }
    ConsoleContent { anchors.fill: parent; open: true }
}
