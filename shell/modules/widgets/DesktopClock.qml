import QtQuick
import qs.config
import qs.components
import qs.services

// Sits on the wallpaper: a poster-sized clock, a greeting for Pankaj and Roo.
// Roo's mood follows the time and how hard the laptop is working.
Item {
    id: root
    implicitWidth: 560
    implicitHeight: 300

    readonly property string mood: Stats.cpu > 0.85 ? "busy"
                                  : (Time.hours >= 23 || Time.hours < 6) ? "sleepy"
                                  : poked ? "happy" : "idle"
    property bool poked: false

    readonly property var lines: [
        "Let's build something crazy today.",
        "Commit early, commit often.",
        "Coffee first. Then code.",
        "Form follows function.",
        "Less, but better.",
        "One more feature. Then sleep."
    ]
    property int lineIndex: 0

    Island {
        id: card
        width: 500
        height: 236
        anchors.bottom: parent.bottom
        color: Theme.surface

        // giant time
        Row {
            x: 22; y: 14
            spacing: 4
            Txt {
                text: Time.hh
                font.pixelSize: 112
                weight: Font.Black
                lineHeight: 0.85
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12
                Geo { width: 18; height: 18; kind: "circle"; fill: Theme.red }
                Geo { width: 18; height: 18; kind: "square"; fill: Theme.blue }
            }
            Txt {
                text: Time.mm
                font.pixelSize: 112
                weight: Font.Black
                lineHeight: 0.85
            }
        }
        Txt {
            x: 26; y: 140
            text: Time.weekday + " · " + Time.dayMonth
            caps: true
            weight: Font.Bold
            font.pixelSize: Theme.size.md
            color: Theme.inkSoft
        }
        Txt {
            x: 26; y: 168
            width: 340
            text: Time.greeting + ", " + Settings.userName + "."
            weight: Font.Bold
            font.pixelSize: Theme.size.xl
        }
        Txt {
            x: 26; y: 200
            width: 340
            text: root.lines[root.lineIndex]
            color: Theme.inkSoft
            font.pixelSize: Theme.size.sm
        }
        // the corner stripe block
        Rectangle {
            x: parent.width - 70; y: 0
            width: 70 - Theme.stroke; height: 34
            color: Theme.yellow
            border.color: Theme.outline; border.width: Theme.stroke
        }
    }

    Mascot {
        id: roo
        visible: Settings.mascot
        s: 112
        mood: root.mood
        x: card.width - 150
        anchors.bottom: card.bottom
        anchors.bottomMargin: card.lift + 6
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                roo.jump()
                root.poked = true
                root.lineIndex = (root.lineIndex + 1) % root.lines.length
                unpoke.restart()
            }
        }
    }
    Timer { id: unpoke; interval: 2500; onTriggered: root.poked = false }

    Connections {
        target: Notifs
        function onArrived() { roo.jump() }
    }
}
