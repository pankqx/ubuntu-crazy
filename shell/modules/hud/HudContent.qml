import QtQuick
import qs.config
import qs.services

// The whole cockpit laid out for a screen: two instrument wings and a ticker.
Item {
    id: root
    property bool animated: true
    readonly property real wingTop: 0
    readonly property real usable: height - wingTop

    HudLeft {
        x: 0
        y: root.wingTop
        available: root.usable
    }
    HudRight {
        x: root.width - width
        y: root.wingTop
        available: root.usable
    }
    HudTicker {
        x: 372 + Theme.gap * 3
        width: root.width - 2 * (372 + Theme.gap * 3)
        visible: width > 300
        animated: root.animated
    }
}
