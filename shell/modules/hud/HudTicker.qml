import QtQuick
import qs.config
import qs.components
import qs.services

// A thin telemetry strip that scrolls across the top of the desktop.
Item {
    id: root
    property bool animated: true
    height: 26
    clip: true

    readonly property string feed: [
        "OVERCLOCK // ROAMSA",
        "HOST " + Host.hostname.toUpperCase(),
        "KERNEL " + Host.kernel,
        "CPU " + Math.round(Stats.cpu * 100) + "%",
        "MEM " + Math.round(Stats.mem.pct * 100) + "%",
        "GPU " + Math.round(Stats.gpu * 100) + "%",
        "TEMP " + (Stats.temps.cpu ? Math.round(Stats.temps.cpu) + "C" : "--"),
        "NET ↓" + Stats.rate(Stats.net.rx) + " ↑" + Stats.rate(Stats.net.tx),
        "LOAD " + Stats.load.map(v => v.toFixed(2)).join("/"),
        "UPTIME " + Stats.duration(Stats.uptime),
        "SENTINEL " + (!Settings.aiEnabled ? "OFF" : Ai.online ? "ONLINE" : "WAITING"),
        "DESIGNED & BUILT BY K S PANKAJ"
    ].join("   ▸   ") + "   ▸   "

    ChamferRect {
        anchors.fill: parent
        fill: Theme.alpha(Theme.bg, 0.6)
        stroke: Theme.line
        cut: 8
        brackets: false
        glow: false
        scanlines: false
    }
    Item {
        anchors.fill: parent
        anchors.leftMargin: 10; anchors.rightMargin: 10
        clip: true
        Row {
            id: strip
            property real off: 0
            x: -off
            anchors.verticalCenter: parent.verticalCenter
            Txt { id: one; text: root.feed; numeric: true; font.pixelSize: 11; color: Theme.alpha(Theme.hero, 0.85) }
            Txt { text: root.feed; numeric: true; font.pixelSize: 11; color: Theme.alpha(Theme.hero, 0.85) }
            NumberAnimation on off {
                running: root.animated && one.implicitWidth > 0
                from: 0; to: one.implicitWidth
                duration: one.implicitWidth * 28
                loops: Animation.Infinite
            }
        }
    }
}
