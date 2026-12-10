import QtQuick
import qs.config
import qs.components

// Shared overlay for every OVERCLOCK wallpaper: vignette, scanlines, a slow
// scan bar, screen-corner frame marks and tiny telemetry labels.
Item {
    id: root
    property bool animated: true
    property string label: "OVERCLOCK"

    // vignette
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.alpha(Theme.bg, 0.55) }
            GradientStop { position: 0.18; color: "transparent" }
            GradientStop { position: 0.82; color: "transparent" }
            GradientStop { position: 1.0; color: Theme.alpha(Theme.bg, 0.7) }
        }
    }
    Image {
        anchors.fill: parent
        source: "../../assets/scan.png"
        fillMode: Image.Tile
        smooth: false
        opacity: 0.9
    }
    // slow scan bar
    Rectangle {
        width: parent.width
        height: 120
        y: -height + (parent.height + height) * scanT
        property real scanT: 0
        NumberAnimation on scanT { from: 0; to: 1; duration: 9000; loops: Animation.Infinite; running: root.animated }
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.85; color: Theme.alpha(Theme.hero, 0.05) }
            GradientStop { position: 1.0; color: Theme.alpha(Theme.hero, 0.14) }
        }
    }
    // frame marks in the four screen corners
    Repeater {
        model: 4
        Item {
            required property int index
            readonly property bool onRight: index % 2 === 1
            readonly property bool onBottom: index >= 2
            x: onRight ? root.width - 70 : 22
            y: onBottom ? root.height - 70 : 72
            width: 48; height: 48
            Rectangle { x: parent.onRight ? 46 : 0; width: 2; height: 48; color: Theme.alpha(Theme.hero, 0.6) }
            Rectangle { y: parent.onBottom ? 46 : 0; width: 48; height: 2; color: Theme.alpha(Theme.hero, 0.6) }
        }
    }
    Txt {
        x: 30; y: root.height - 40
        text: root.label + "  //  " + Theme.n.name.toUpperCase() + (root.animated ? "  //  " + Time.hhmm : "")
        numeric: true
        font.pixelSize: 11
        color: Theme.alpha(Theme.hero, 0.55)
    }
}
