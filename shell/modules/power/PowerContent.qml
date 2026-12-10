import QtQuick
import qs.config
import qs.components
import qs.services

// Power menu: five giant geometric buttons. Restart and Shut down ask for a
// second press, so you can't do it by accident.
Item {
    id: root
    property bool open: true
    property string armed: ""
    signal closeRequested()

    onOpenChanged: armed = ""

    readonly property var actions: [
        { key: "lock",     label: "Lock",      icon: "lock",    shape: "square",     tone: 2, confirm: false },
        { key: "suspend",  label: "Sleep",     icon: "sleep",   shape: "circle",     tone: 3, confirm: false },
        { key: "logout",   label: "Log out",   icon: "logout",  shape: "semicircle", tone: 1, confirm: true },
        { key: "reboot",   label: "Restart",   icon: "restart", shape: "diamond",    tone: 1, confirm: true },
        { key: "poweroff", label: "Shut down", icon: "power",   shape: "triangle",   tone: 0, confirm: true }
    ]

    function run(a) {
        if (a.confirm && armed !== a.key) { armed = a.key; return }
        root.closeRequested()
        if (a.key === "lock") Session.lock()
        else if (a.key === "suspend") Session.suspend()
        else if (a.key === "logout") Session.logout()
        else if (a.key === "reboot") Session.reboot()
        else if (a.key === "poweroff") Session.poweroff()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.dark ? "#000000" : Theme.ink, 0.82)
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        MouseArea { anchors.fill: parent; onClicked: root.closeRequested() }
    }

    Column {
        anchors.centerIn: parent
        spacing: 40

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Theme.cyber ? (root.armed === "" ? "POWER // OPERATOR " + Settings.userName.toUpperCase() : "CONFIRM: PRESS AGAIN")
                                  : root.armed === "" ? "See you soon, " + Settings.userName : "Press again to confirm"
                color: Theme.cyber ? (root.armed === "" ? Theme.hero : Theme.danger) : "#F1EFEA"
                weight: Font.Black
                font.pixelSize: Theme.size.xxl
                font.letterSpacing: Theme.cyber ? 4 : 0
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Theme.cyber ? "UPTIME " + Stats.duration(Stats.uptime) + "  //  ESC TO ABORT" : "Up for " + Stats.duration(Stats.uptime) + "  ·  Esc to cancel"
                numeric: Theme.cyber
                color: "#A9A9B2"
                font.pixelSize: Theme.size.md
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 34
            Repeater {
                model: root.actions
                Item {
                    id: btn
                    required property var modelData
                    required property int index
                    width: 150; height: 200
                    readonly property bool hot: area.containsMouse
                    readonly property bool isArmed: root.armed === modelData.key

                    // staggered drop-in
                    y: root.open ? 0 : -60
                    opacity: root.open ? 1 : 0
                    Behavior on y { SequentialAnimation { PauseAnimation { duration: btn.index * 45 } NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack; easing.overshoot: Theme.bounce * 1.5 } } }
                    Behavior on opacity { NumberAnimation { duration: Theme.fast } }

                    // OVERCLOCK: a neon hex cell; armed ones turn alert-red and pulse
                    Item {
                        visible: Theme.cyber
                        width: 150; height: 150
                        Geo {
                            id: cell
                            anchors.centerIn: parent
                            width: 150; height: 132
                            kind: "hex"
                            fill: btn.isArmed ? Theme.alpha(Theme.danger, 0.25) : btn.hot ? Theme.alpha(Theme.hero, 0.18) : Theme.alpha(Theme.bg, 0.6)
                            stroke: btn.isArmed ? Theme.danger : btn.hot ? Theme.hero : Theme.alpha(Theme.hero, 0.4)
                            strokeWidth: btn.hot || btn.isArmed ? 2.5 : 1.5
                            scale: area.pressed ? 0.94 : btn.hot ? 1.05 : 1
                            Behavior on scale { NumberAnimation { duration: Theme.fast } }
                            SequentialAnimation on opacity {
                                running: btn.isArmed
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.55; duration: 260 }
                                NumberAnimation { to: 1; duration: 260 }
                            }
                        }
                        Geo {
                            anchors.centerIn: parent
                            width: 172; height: 150
                            kind: "hex"
                            visible: btn.hot || btn.isArmed
                            fill: "transparent"
                            stroke: Theme.alpha(btn.isArmed ? Theme.danger : Theme.hero, 0.35)
                            strokeWidth: 1
                        }
                        Glyph {
                            anchors.centerIn: parent
                            name: btn.modelData.icon
                            size: 46
                            weight: 2
                            color: btn.isArmed ? Theme.danger : btn.hot ? Theme.hero : Theme.ink
                            accent: Theme.hero
                        }
                    }
                    Item {
                        id: shapeBox
                        visible: !Theme.cyber
                        width: 150; height: 150
                        Geo {
                            x: 7; y: 7; width: 143; height: 143
                            kind: btn.modelData.shape
                            fill: "#000000"
                        }
                        Geo {
                            id: face
                            width: 143; height: 143
                            x: area.pressed ? 7 : 0
                            y: area.pressed ? 7 : (btn.hot ? -6 : 0)
                            kind: btn.modelData.shape
                            fill: btn.isArmed ? Theme.red : (btn.hot ? Theme.accent(btn.modelData.tone) : "#F1EFEA")
                            stroke: "#121212"
                            strokeWidth: 4
                            rotation: btn.isArmed ? 8 : 0
                            Behavior on y { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 3 } }
                            Behavior on fill { ColorAnimation { duration: Theme.fast } }
                            SequentialAnimation on rotation {
                                running: btn.isArmed
                                loops: Animation.Infinite
                                NumberAnimation { to: -6; duration: 90 }
                                NumberAnimation { to: 6; duration: 90 }
                            }
                        }
                        Glyph {
                            anchors.centerIn: face
                            anchors.verticalCenterOffset: btn.modelData.shape === "triangle" ? 22 : btn.modelData.shape === "semicircle" ? 26 : 0
                            name: btn.modelData.icon
                            size: 42
                            weight: 2.8
                            color: btn.isArmed ? "#FFFFFF" : "#121212"
                        }
                    }
                    Txt {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: shapeBox.bottom
                        anchors.topMargin: 14
                        text: btn.modelData.label
                        color: Theme.cyber ? (btn.isArmed ? Theme.danger : btn.hot ? Theme.hero : Theme.ink) : "#F1EFEA"
                        caps: true
                        weight: Font.Bold
                        font.pixelSize: Theme.size.md
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.run(btn.modelData)
                    }
                }
            }
        }
    }

    focus: open
    Keys.onEscapePressed: root.closeRequested()
}
