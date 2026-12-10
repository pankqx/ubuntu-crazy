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
                text: root.armed === "" ? "See you soon, " + Settings.userName : "Press again to confirm"
                color: "#F1EFEA"
                weight: Font.Black
                font.pixelSize: Theme.size.xxl
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Up for " + Stats.duration(Stats.uptime) + "  ·  Esc to cancel"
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

                    Item {
                        id: shapeBox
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
                        color: "#F1EFEA"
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
