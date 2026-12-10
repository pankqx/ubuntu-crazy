import QtQuick
import qs.config

// ROO — the Bauhaus Play mascot. A yellow circle with a red triangle hat and blue
// half-moon feet. Moods: "idle", "happy", "busy", "sleepy", "surprised".
// Call jump() to make Roo hop (new notification, app launched...).
Item {
    id: root

    property string mood: "idle"
    property real s: 96                 // overall size
    property bool animated: true
    property color headColor: Theme.yellow
    property color hatColor: Theme.red
    property color feetColor: Theme.blue

    implicitWidth: s
    implicitHeight: s * 1.25

    function jump() { hop.restart() }

    Item {
        id: body
        width: root.s
        height: root.s * 1.25
        transformOrigin: Item.Bottom

        // gentle breathing bob
        property real bob: 0
        SequentialAnimation on bob {
            running: root.animated && root.mood !== "busy"
            loops: Animation.Infinite
            NumberAnimation { to: -root.s * 0.04; duration: root.mood === "sleepy" ? 1800 : 1100; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0; duration: root.mood === "sleepy" ? 1800 : 1100; easing.type: Easing.InOutSine }
        }
        // nervous shake when the machine is working hard
        SequentialAnimation on rotation {
            running: root.animated && root.mood === "busy"
            loops: Animation.Infinite
            NumberAnimation { to: 4; duration: 70 }
            NumberAnimation { to: -4; duration: 140 }
            NumberAnimation { to: 0; duration: 70 }
            PauseAnimation { duration: 260 }
        }
        transform: Translate { id: lift; y: body.bob }

        // feet
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            spacing: root.s * 0.08
            Repeater {
                model: 2
                Geo {
                    kind: "semicircle"
                    width: root.s * 0.3; height: root.s * 0.15
                    fill: root.feetColor
                    stroke: Theme.outline
                    strokeWidth: Math.max(2, root.s * 0.028)
                }
            }
        }

        // head
        Rectangle {
            id: head
            width: root.s * 0.86
            height: width
            radius: width / 2
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.s * 0.1
            color: root.headColor
            border.color: Theme.outline
            border.width: Math.max(2, root.s * 0.032)
            antialiasing: true

            // cheeks
            Repeater {
                model: 2
                Rectangle {
                    width: head.width * 0.14; height: width * 0.6
                    radius: height / 2
                    color: Theme.alpha(root.hatColor, 0.45)
                    x: index === 0 ? head.width * 0.13 : head.width * 0.73
                    y: head.height * 0.56
                }
            }

            // eyes
            Repeater {
                model: 2
                Item {
                    id: eye
                    width: head.width * 0.15
                    height: width
                    x: index === 0 ? head.width * 0.28 : head.width * 0.57
                    y: head.height * 0.34

                    // round open eye
                    Rectangle {
                        visible: root.mood === "idle" || root.mood === "busy" || root.mood === "surprised"
                        anchors.centerIn: parent
                        width: parent.width * (root.mood === "surprised" ? 1.25 : 1)
                        height: width * blink.open
                        radius: width / 2
                        color: Theme.outline
                        Rectangle { // sparkle
                            width: parent.width * 0.32; height: width; radius: width / 2
                            color: "white"; x: parent.width * 0.55; y: parent.height * 0.15
                            visible: blink.open > 0.6
                        }
                    }
                    // happy ^ eye
                    Geo {
                        visible: root.mood === "happy"
                        anchors.centerIn: parent
                        kind: "semicircle"
                        width: parent.width * 1.2; height: parent.width * 0.6
                        fill: Theme.outline
                    }
                    // sleepy — eye shut
                    Rectangle {
                        visible: root.mood === "sleepy"
                        anchors.centerIn: parent
                        width: parent.width * 1.1; height: Math.max(2, root.s * 0.03)
                        color: Theme.outline
                    }
                }
            }

            // mouth
            Geo {
                id: mouth
                visible: root.mood === "idle" || root.mood === "happy"
                kind: "semicircle"
                width: head.width * (root.mood === "happy" ? 0.3 : 0.22)
                height: width / 2
                rotation: 180
                anchors.horizontalCenter: parent.horizontalCenter
                y: head.height * 0.6
                fill: root.hatColor
                stroke: Theme.outline
                strokeWidth: Math.max(1.5, root.s * 0.022)
            }
            Rectangle {
                visible: root.mood === "surprised" || root.mood === "busy"
                width: head.width * (root.mood === "surprised" ? 0.14 : 0.2)
                height: root.mood === "surprised" ? width : width * 0.35
                radius: root.mood === "surprised" ? width / 2 : 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: head.height * 0.64
                color: Theme.outline
            }
            Rectangle {
                visible: root.mood === "sleepy"
                width: head.width * 0.12; height: width * 0.5; radius: height / 2
                anchors.horizontalCenter: parent.horizontalCenter
                y: head.height * 0.66
                color: Theme.outline
            }

            // sweat drop when busy
            Geo {
                visible: root.mood === "busy"
                kind: "triangle"
                width: head.width * 0.12; height: width * 1.3
                x: head.width * 0.84; y: head.height * 0.18
                fill: Theme.blue
                stroke: Theme.outline
                strokeWidth: 1.5
                SequentialAnimation on y {
                    running: root.animated && root.mood === "busy"
                    loops: Animation.Infinite
                    NumberAnimation { from: head.height * 0.14; to: head.height * 0.36; duration: 700; easing.type: Easing.InQuad }
                    PauseAnimation { duration: 200 }
                }
            }
        }

        // hat
        Geo {
            id: hat
            kind: "triangle"
            width: root.s * 0.4
            height: root.s * 0.38
            x: head.x + head.width * 0.36
            y: head.y - height * 0.72
            fill: root.hatColor
            stroke: Theme.outline
            strokeWidth: Math.max(2, root.s * 0.03)
            transformOrigin: Item.Bottom
            rotation: 14
            SequentialAnimation on rotation {
                running: root.animated
                loops: Animation.Infinite
                NumberAnimation { to: 20; duration: 1300; easing.type: Easing.InOutSine }
                NumberAnimation { to: 10; duration: 1300; easing.type: Easing.InOutSine }
            }
            Rectangle { // pom-pom
                width: parent.width * 0.26; height: width; radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                y: -height * 0.55
                color: Theme.surface
                border.color: Theme.outline
                border.width: 2
            }
        }

        // Zzz when sleepy
        Repeater {
            model: root.mood === "sleepy" ? 3 : 0
            Txt {
                text: "z"
                weight: Font.Black
                font.pixelSize: root.s * (0.14 + index * 0.05)
                color: Theme.blue
                x: root.s * (0.82 + index * 0.1)
                property real t: 0
                y: root.s * (0.25 - index * 0.12) - t * root.s * 0.1
                opacity: 1 - t
                NumberAnimation on t { from: 0; to: 1; duration: 2200; loops: Animation.Infinite; running: root.animated }
            }
        }
    }

    // blink controller
    QtObject {
        id: blink
        property real open: 1
    }
    SequentialAnimation {
        running: root.animated
        loops: Animation.Infinite
        PauseAnimation { duration: 2600 }
        NumberAnimation { target: blink; property: "open"; to: 0.1; duration: 70 }
        NumberAnimation { target: blink; property: "open"; to: 1; duration: 90 }
        PauseAnimation { duration: 1700 }
        NumberAnimation { target: blink; property: "open"; to: 0.1; duration: 70 }
        NumberAnimation { target: blink; property: "open"; to: 1; duration: 90 }
        PauseAnimation { duration: 150 }
        NumberAnimation { target: blink; property: "open"; to: 0.1; duration: 60 }
        NumberAnimation { target: blink; property: "open"; to: 1; duration: 80 }
    }

    // hop
    SequentialAnimation {
        id: hop
        NumberAnimation { target: body; property: "scale"; to: 0.86; duration: 90 }
        ParallelAnimation {
            NumberAnimation { target: body; property: "scale"; to: 1.08; duration: 180; easing.type: Easing.OutQuad }
            NumberAnimation { target: body; property: "y"; to: -root.s * 0.3; duration: 220; easing.type: Easing.OutQuad }
        }
        ParallelAnimation {
            NumberAnimation { target: body; property: "y"; to: 0; duration: 380; easing.type: Easing.OutBounce }
            NumberAnimation { target: body; property: "scale"; to: 1; duration: 380; easing.type: Easing.OutBack }
        }
    }
}
