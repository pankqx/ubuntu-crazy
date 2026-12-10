import QtQuick
import qs.config

// Picks the generative art style from Settings. Changing style or pressing
// "shuffle" cross-fades to the new composition.
Item {
    id: root
    clip: true
    // each skin keeps its own wallpaper choice
    property string style: Theme.cyber ? Settings.wallpaperCyber : Settings.wallpaper
    property int seed: Settings.wallpaperSeed
    property bool animated: Settings.wallpaperAnimated

    readonly property var styles: ({
        "composition": artTiles,
        "orbit": artOrbit,
        "grid": artGrid,
        "bloom": artBloom,
        "hexradar": artHexRadar,
        "circuit": artCircuit,
        "datarain": artDataRain,
        "reactor": artReactor
    })
    readonly property var bauhausStyles: ["composition", "orbit", "grid", "bloom"]
    readonly property var cyberStyles: ["hexradar", "circuit", "datarain", "reactor"]

    Component { id: artTiles; ArtTiles { seed: root.seed; animated: root.animated } }
    Component { id: artOrbit; ArtOrbit { seed: root.seed; animated: root.animated } }
    Component { id: artGrid;  ArtGrid  { seed: root.seed; animated: root.animated } }
    Component { id: artBloom; ArtBloom { seed: root.seed; animated: root.animated } }
    Component { id: artHexRadar; ArtHexRadar { seed: root.seed; animated: root.animated } }
    Component { id: artCircuit;  ArtCircuit  { seed: root.seed; animated: root.animated } }
    Component { id: artDataRain; ArtDataRain { seed: root.seed; animated: root.animated } }
    Component { id: artReactor;  ArtReactor  { seed: root.seed; animated: root.animated } }

    Loader {
        id: current
        anchors.fill: parent
        sourceComponent: root.styles[root.style] ?? (Theme.cyber ? artHexRadar : artTiles)
    }

    // cross-fade cover when the composition changes
    Rectangle {
        id: flash
        anchors.fill: parent
        color: Theme.bg
        opacity: 0
    }
    SequentialAnimation {
        id: swap
        PropertyAction { target: flash; property: "opacity"; value: 1 }
        PauseAnimation { duration: 80 }
        NumberAnimation { target: flash; property: "opacity"; to: 0; duration: Theme.ms(520); easing.type: Easing.OutQuad }
    }
    onStyleChanged: swap.restart()
    onSeedChanged: swap.restart()
}
