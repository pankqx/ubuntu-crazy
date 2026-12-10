import QtQuick
import qs.config
import qs.modules.wallpaper
Rectangle {
    width: 1920; height: 1080; color: "black"
    Grid {
        columns: 2; spacing: 4
        Repeater {
            model: ["composition", "orbit", "grid", "bloom"]
            WallpaperArt { width: 958; height: 538; style: modelData; seed: 11; animated: false }
        }
    }
}
