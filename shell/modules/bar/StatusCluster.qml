import QtQuick
import qs.config
import qs.components
import qs.services

// Network · Bluetooth · Volume · Battery · Notifications, as one strip.
// Scroll on the speaker to change volume. Click anything for the control centre.
Item {
    id: root
    signal clicked()
    implicitWidth: row.implicitWidth + 18
    implicitHeight: 34

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 12

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            size: 20
            name: !Network.wifiEnabled && Network.kind !== "ethernet" ? "wifi-off"
                : Network.kind === "ethernet" ? "ethernet" : (Network.connected ? "wifi" : "wifi-off")
            opacity: Network.connected ? 1 : 0.45
        }
        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            visible: Bt.available
            size: 20
            name: "bluetooth"
            color: Bt.connected.length > 0 ? Theme.blue : Theme.ink
            opacity: Bt.enabled ? 1 : 0.35
        }
        Item {
            width: vol.width; height: 34
            Glyph {
                id: vol
                anchors.verticalCenter: parent.verticalCenter
                size: 20
                name: Audio.muted || Audio.volume === 0 ? "mute" : "volume"
            }
            WheelHandler { onWheel: e => Audio.step(e.angleDelta.y > 0 ? 0.05 : -0.05) }
        }

        // battery as a geometric cell
        Row {
            visible: Battery.available
            spacing: 5
            anchors.verticalCenter: parent.verticalCenter
            Item {
                width: 30; height: 16
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                    id: cell
                    width: 26; height: 16
                    color: "transparent"
                    border.color: Theme.outline
                    border.width: 2
                    Rectangle {
                        x: 3; y: 3
                        height: parent.height - 6
                        width: (parent.width - 6) * Battery.percent
                        color: Battery.low ? Theme.red : (Battery.charging ? Theme.fourth : Theme.ink)
                        SequentialAnimation on opacity {
                            running: Battery.low
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.2; duration: 500 }
                            NumberAnimation { to: 1; duration: 500 }
                        }
                    }
                }
                Rectangle { x: 26; y: 5; width: 3; height: 6; color: Theme.outline }
                Glyph {
                    visible: Battery.charging
                    anchors.centerIn: cell
                    name: "bolt"; size: 14
                    color: Theme.yellow
                }
            }
            Txt {
                text: Math.round(Battery.percent * 100) + "%"
                numeric: true
                weight: Font.Bold
                font.pixelSize: Theme.size.sm
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // notifications bell with a count badge
        Item {
            width: 24; height: 34
            Glyph {
                anchors.centerIn: parent
                size: 20
                name: Settings.dnd ? "bell-off" : "bell"
            }
            Rectangle {
                visible: Notifs.count > 0 && !Settings.dnd
                width: 15; height: 15; radius: 8
                x: 12; y: 3
                color: Theme.red
                border.color: Theme.outline; border.width: 2
                Txt {
                    anchors.centerIn: parent
                    text: Notifs.count > 9 ? "9" : Notifs.count
                    color: "white"
                    font.pixelSize: 9
                    weight: Font.Black
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton
        onClicked: root.clicked()
        z: -1
    }
}
