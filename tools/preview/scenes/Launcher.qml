import QtQuick
import qs.config
import qs.modules.wallpaper
import qs.modules.launcher
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; animated: false }
    LauncherContent { anchors.fill: parent; open: true }
}
