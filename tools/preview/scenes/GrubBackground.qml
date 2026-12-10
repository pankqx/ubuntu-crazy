import QtQuick
import qs.config
import qs.components
import qs.modules.wallpaper
// Background for the GRUB boot menu: art on the right, a clean paper panel
// on the left where GRUB draws the menu.
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; style: "composition"; seed: 21; animated: false }
    Rectangle { x: 120; y: 150; width: 860; height: 800; color: Theme.shadow }
    Rectangle { x: 108; y: 138; width: 860; height: 800; color: Theme.bg; border.color: Theme.outline; border.width: 6 }
    Row {
        x: 150; y: 180; spacing: 10
        Geo { kind: "square"; width: 34; height: 34; fill: Theme.red; stroke: Theme.outline; strokeWidth: 3 }
        Geo { kind: "circle"; width: 34; height: 34; fill: Theme.yellow; stroke: Theme.outline; strokeWidth: 3 }
        Geo { kind: "triangle"; width: 34; height: 34; fill: Theme.blue; stroke: Theme.outline; strokeWidth: 3 }
    }
}
