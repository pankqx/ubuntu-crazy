import QtQuick
import qs.config
import qs.components
import qs.modules.wallpaper

// The Bauhaus lock screen. Your password shows up as a little parade of shapes
// instead of dots. A wrong password shakes the card and startles Roo.
Item {
    id: root
    property bool busy: false
    property string message: ""
    property bool failed: false
    property bool unlocking: false
    signal submit(string password)

    function shake() { failed = true; shakeAnim.restart(); field.text = "" }
    function focusInput() { field.forceActiveFocus() }

    WallpaperArt { anchors.fill: parent; style: "bloom"; animated: true }
    Rectangle { anchors.fill: parent; color: Theme.alpha(Theme.bg, 0.35) }

    // giant clock, printed on its own block, top-left
    Island {
        x: 70; y: 60
        width: clockCol.implicitWidth + 70
        height: clockCol.implicitHeight + 44
        lift: 10
        Column {
            id: clockCol
            x: 30; y: 14
            spacing: -6
            Txt { text: Time.hhmm; font.pixelSize: 180; weight: Font.Black; lineHeight: 0.85 }
            Txt { x: 8; text: Time.weekday + " · " + Time.dayMonth; caps: true; weight: Font.Bold; font.pixelSize: Theme.size.xl; color: Theme.inkSoft }
        }
        Rectangle {
            width: 90; height: 24
            x: parent.width - 10 - width - 10; y: 0
            color: Theme.red
            border.color: Theme.outline; border.width: Theme.stroke
        }
    }

    Island {
        id: card
        width: 520
        height: 330
        lift: 8
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 120
        scale: root.unlocking ? 0.2 : 1
        opacity: root.unlocking ? 0 : 1
        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.InBack } }
        Behavior on opacity { NumberAnimation { duration: Theme.med } }

        transform: Translate { id: shakeX; x: 0 }
        SequentialAnimation {
            id: shakeAnim
            loops: 2
            NumberAnimation { target: shakeX; property: "x"; to: -18; duration: 50 }
            NumberAnimation { target: shakeX; property: "x"; to: 18; duration: 90 }
            NumberAnimation { target: shakeX; property: "x"; to: 0; duration: 50 }
        }

        Mascot {
            id: roo
            s: 96
            x: 30; y: 26
            mood: root.failed ? "surprised" : root.busy ? "busy" : "happy"
            visible: Settings.mascot
        }
        Column {
            x: roo.visible ? 150 : 30
            y: 40
            spacing: 6
            Txt { text: "Welcome back,"; color: Theme.inkSoft; font.pixelSize: Theme.size.lg }
            Txt { text: Settings.userName + "."; weight: Font.Black; font.pixelSize: Theme.size.xxl }
        }

        // the password field: shapes instead of dots
        Rectangle {
            id: box
            x: 30
            y: 170
            width: card.width - 60 - card.lift
            height: 64
            color: Theme.surface
            border.color: root.failed ? Theme.red : (field.activeFocus ? Theme.hero : Theme.outline)
            border.width: Theme.stroke + 1
            clip: true

            TextInput {
                id: field
                anchors.fill: parent
                opacity: 0
                echoMode: TextInput.Password
                focus: true
                enabled: !root.busy
                onTextChanged: if (text.length) root.failed = false
                onAccepted: if (text.length) root.submit(text)
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                x: 16
                spacing: 6
                Repeater {
                    model: field.text.length
                    Geo {
                        required property int index
                        width: 22; height: 22
                        kind: Theme.shapeFor(index)
                        fill: Theme.accent(index)
                        stroke: Theme.outline; strokeWidth: 2
                        scale: 0
                        Component.onCompleted: scale = 1
                        Behavior on scale { NumberAnimation { duration: Theme.fast; easing.type: Easing.OutBack; easing.overshoot: 4 } }
                    }
                }
            }
            Txt {
                visible: field.text.length === 0
                x: 18
                anchors.verticalCenter: parent.verticalCenter
                text: root.busy ? "Checking…" : root.message !== "" ? root.message : "Type your password"
                color: root.failed ? Theme.red : Theme.inkFaint
                font.pixelSize: Theme.size.lg
            }
            MouseArea { anchors.fill: parent; onClicked: field.forceActiveFocus() }
        }
        Txt {
            x: 30
            y: 252
            text: root.failed ? "Nope — try again." : "Enter to unlock"
            color: root.failed ? Theme.red : Theme.inkSoft
            weight: Font.DemiBold
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 30 + card.lift
            y: 244
            spacing: 6
            Repeater {
                model: ["square", "circle", "triangle"]
                Geo { required property string modelData; required property int index; kind: modelData; width: 16; height: 16; fill: Theme.accent(index) }
            }
            Txt { text: "ROAMSA"; font.family: Theme.display; font.pixelSize: Theme.size.md }
        }
    }

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        text: "designed & built by K S Pankaj"
        caps: true
        weight: Font.Bold
        font.pixelSize: Theme.size.xs
        color: Theme.inkSoft
    }
}
