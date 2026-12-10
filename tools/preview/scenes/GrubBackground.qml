import QtQuick
import qs.config
import qs.components
import qs.modules.wallpaper
// Background for the GRUB boot menu: art on the right, a clean panel on the
// left where GRUB draws the menu. Bauhaus: paper card with the three shapes.
// OVERCLOCK: a dark cut-corner console over the hex radar.
Item {
    width: 1920; height: 1080
    WallpaperArt { anchors.fill: parent; style: Theme.cyber ? "hexradar" : "composition"; seed: 21; animated: false }
    // Bauhaus
    Rectangle { visible: !Theme.cyber; x: 120; y: 150; width: 860; height: 800; color: Theme.shadow }
    Rectangle { visible: !Theme.cyber; x: 108; y: 138; width: 860; height: 800; color: Theme.bg; border.color: Theme.outline; border.width: 6 }
    Row {
        visible: !Theme.cyber
        x: 150; y: 180; spacing: 10
        Geo { kind: "square"; width: 34; height: 34; fill: Theme.red; stroke: Theme.outline; strokeWidth: 3 }
        Geo { kind: "circle"; width: 34; height: 34; fill: Theme.yellow; stroke: Theme.outline; strokeWidth: 3 }
        Geo { kind: "triangle"; width: 34; height: 34; fill: Theme.blue; stroke: Theme.outline; strokeWidth: 3 }
    }
    // OVERCLOCK
    ChamferRect { visible: Theme.cyber; x: 108; y: 138; width: 860; height: 800; cut: 34; fill: Theme.alpha(Theme.bg, 0.94) }
    Row {
        visible: Theme.cyber
        x: 150; y: 186; spacing: 8
        Repeater { model: 3; Geo { required property int index; kind: "hex"; width: 30; height: 26; fill: Theme.alpha(Theme.hero, 1 - index * 0.3) } }
    }
}
