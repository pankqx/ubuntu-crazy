import QtQuick
import QtQuick.Effects
import qs.config
import qs.components
import qs.services

// Now playing: album art spins on a record while music plays.
Island {
    id: root
    implicitHeight: 140
    color: Theme.surface

    Item {
        id: disc
        x: 14; y: 14
        width: 96; height: 96
        Rectangle { anchors.fill: parent; radius: 48; color: Theme.outline }
        // Bauhaus record label (shown when the player has no artwork)
        Item {
            anchors.fill: parent; anchors.margins: 6
            Rectangle { anchors.fill: parent; radius: width / 2; color: Theme.red }
            Geo { kind: "semicircle"; width: parent.width; height: parent.height / 2; y: parent.height / 2; rotation: 180; fill: Theme.yellow }
            Geo { kind: "triangle"; width: parent.width * 0.34; height: width * 0.9; x: parent.width * 0.33; y: parent.height * 0.16; fill: Theme.blue }
        }
        // real album art, cropped to a circle
        Image {
            id: art
            anchors.fill: parent; anchors.margins: 6
            source: Media.art
            fillMode: Image.PreserveAspectCrop
            visible: false
        }
        Rectangle { id: artMask; anchors.fill: art; radius: width / 2; visible: false; layer.enabled: true }
        MultiEffect {
            anchors.fill: art
            source: art
            visible: Media.art !== "" && art.status === Image.Ready
            maskEnabled: true
            maskSource: artMask
        }
        Rectangle { width: 14; height: 14; radius: 7; anchors.centerIn: parent; color: Theme.surface; border.color: Theme.outline; border.width: 2 }
        RotationAnimation on rotation {
            running: Media.playing
            from: 0; to: 360; duration: 6000; loops: Animation.Infinite
        }
    }

    Column {
        x: disc.x + disc.width + 16
        y: 16
        width: root.width - x - 20 - root.lift
        spacing: 2
        Txt { text: Media.title; weight: Font.Bold; font.pixelSize: Theme.size.lg; width: parent.width }
        Txt { text: Media.artist; color: Theme.inkSoft; font.pixelSize: Theme.size.sm; width: parent.width }
        Item { width: 1; height: 8 }
        Row {
            spacing: 10
            CircleButton { diameter: 34; icon: "prev"; onClicked: Media.previous() }
            CircleButton { diameter: 34; icon: Media.playing ? "pause" : "play"; active: true; activeColor: Theme.red; onClicked: Media.toggle() }
            CircleButton { diameter: 34; icon: "next"; onClicked: Media.next() }
        }
        Item { width: 1; height: 8 }
        Rectangle {
            width: parent.width
            height: 6
            color: Theme.surfaceAlt
            Rectangle { width: parent.width * Media.progress; height: parent.height; color: Theme.blue }
        }
    }
}
