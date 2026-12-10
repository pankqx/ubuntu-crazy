import QtQuick
import qs.config
import qs.components
import qs.services
import qs.modules.wallpaper

// The OVERCLOCK lock screen: an access terminal. Each character you type
// lights a hex cell; a wrong password glitches the panel and logs ACCESS
// DENIED; the right one flashes ACCESS GRANTED and dissolves.
Item {
    id: root
    property bool busy: false
    property string message: ""
    property bool failed: false
    property bool unlocking: false
    property int attempts: 0
    signal submit(string password)

    function shake() { failed = true; attempts++; glitch.restart(); field.text = "" }
    function focusInput() { field.forceActiveFocus() }

    WallpaperArt { anchors.fill: parent; style: "reactor"; animated: true }
    Rectangle { anchors.fill: parent; color: Theme.alpha(Theme.bg, 0.55) }

    // ── clock, top-left ────────────────────────────────────────────────────
    Column {
        x: 80; y: 70
        spacing: 4
        Row {
            spacing: 6
            Txt { text: Time.hh; font.family: Theme.display; font.pixelSize: 150; weight: Font.Bold; color: Theme.hero; style: Text.Raised; styleColor: Theme.alpha(Theme.hero, 0.3) }
            Txt { text: ":"; font.family: Theme.display; font.pixelSize: 150; weight: Font.Bold; color: Theme.hero; opacity: Time.seconds % 2 ? 0.25 : 1 }
            Txt { text: Time.mm; font.family: Theme.display; font.pixelSize: 150; weight: Font.Bold; color: Theme.hero; style: Text.Raised; styleColor: Theme.alpha(Theme.hero, 0.3) }
            Txt { anchors.bottom: parent.bottom; anchors.bottomMargin: 34; text: String(Time.seconds).padStart(2, "0"); numeric: true; font.pixelSize: 40; weight: Font.Bold; color: Theme.ink }
        }
        Txt { text: Time.weekday + " // " + Qt.formatDate(Time.now, "dd MMM yyyy"); caps: true; font.pixelSize: 20; weight: Font.Bold; color: Theme.ink }
        Row {
            spacing: 10
            topPadding: 8
            Rectangle { width: 10; height: 10; y: 4; color: Theme.danger
                SequentialAnimation on opacity { loops: Animation.Infinite; NumberAnimation { to: 0.2; duration: 600 } NumberAnimation { to: 1; duration: 600 } }
            }
            Txt { text: "SYSTEM LOCKED // " + (Host.hostname || "roamsa").toUpperCase(); numeric: true; font.pixelSize: 13; color: Theme.inkSoft }
        }
    }

    // ── the access panel ───────────────────────────────────────────────────
    Item {
        id: panel
        width: 660
        height: 330
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 110
        opacity: root.unlocking ? 0 : 1
        scale: root.unlocking ? 1.08 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.med } }
        Behavior on scale { NumberAnimation { duration: Theme.med; easing.type: Easing.OutCubic } }
        transform: Translate { id: jolt; x: 0 }

        // glitch: jolts sideways while colour-shifted copies of the edge flicker
        SequentialAnimation {
            id: glitch
            NumberAnimation { target: jolt; property: "x"; to: -22; duration: 40 }
            NumberAnimation { target: jolt; property: "x"; to: 16; duration: 50 }
            NumberAnimation { target: jolt; property: "x"; to: -9; duration: 50 }
            NumberAnimation { target: jolt; property: "x"; to: 0; duration: 60 }
        }
        ChamferRect {
            x: jolt.x * -0.8; anchors.top: parent.top; anchors.bottom: parent.bottom; width: parent.width
            visible: glitch.running
            fill: "transparent"; stroke: Theme.p.c3; glow: false; brackets: false; scanlines: false; cut: 22
        }
        ChamferRect {
            anchors.fill: parent
            cut: 22
            fill: Theme.alpha(Theme.bg, 0.86)
            accent: root.failed ? Theme.danger : Theme.hero
            stroke: root.failed ? Theme.danger : Theme.outline
            hot: field.activeFocus || root.failed
        }

        // header
        Row {
            x: 26; y: 18
            spacing: 10
            Glyph { name: "lock"; size: 18; color: root.failed ? Theme.danger : Theme.hero; anchors.verticalCenter: parent.verticalCenter }
            Txt { text: "SECURE ACCESS // ROAMSA OVERCLOCK"; caps: true; font.pixelSize: 12; weight: Font.Bold; color: root.failed ? Theme.danger : Theme.hero; anchors.verticalCenter: parent.verticalCenter }
        }
        Txt { anchors.right: parent.right; anchors.rightMargin: 26; y: 20; text: "NODE " + (Host.hostname || "local").toUpperCase(); numeric: true; font.pixelSize: 11; color: Theme.inkSoft }
        Rectangle { x: 26; y: 48; width: parent.width - 52; height: 1; color: Theme.line }

        Mascot {
            id: core
            x: 26; y: 70
            s: 120
            mood: root.unlocking ? "happy" : root.failed ? "surprised" : root.busy ? "thinking" : "idle"
            load: Stats.cpu
        }
        Column {
            x: 170; y: 72
            spacing: 2
            Txt { text: "OPERATOR"; numeric: true; font.pixelSize: 11; color: Theme.inkSoft }
            Txt { text: Settings.userName.toUpperCase(); font.family: Theme.display; font.pixelSize: 38; weight: Font.Bold; font.letterSpacing: 4; color: Theme.ink }
            Txt { text: "CLEARANCE: OWNER // DESIGNED & BUILT BY K S PANKAJ"; numeric: true; font.pixelSize: 10; color: Theme.inkSoft }
        }

        // the password line: one lit hex per character
        Item {
            id: line
            x: 170; y: 176
            width: panel.width - 170 - 26
            height: 52
            Rectangle {
                anchors.fill: parent
                color: Theme.surfaceSunk
                border.color: root.failed ? Theme.danger : field.activeFocus ? Theme.hero : Theme.line
                border.width: 1
            }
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
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5
                Txt { text: ">"; numeric: true; font.pixelSize: 20; weight: Font.Bold; color: Theme.hero; anchors.verticalCenter: parent.verticalCenter }
                Repeater {
                    model: Math.min(field.text.length, 18)
                    Geo {
                        required property int index
                        width: 18; height: 16
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "hex"
                        fill: index === field.text.length - 1 ? Theme.ink : Theme.hero
                        scale: 0
                        Component.onCompleted: scale = 1
                        Behavior on scale { NumberAnimation { duration: 90 } }
                    }
                }
                Rectangle {
                    width: 10; height: 22
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.hero
                    visible: field.activeFocus && !root.busy
                    SequentialAnimation on opacity { loops: Animation.Infinite; NumberAnimation { to: 0; duration: 450 } NumberAnimation { to: 1; duration: 450 } }
                }
            }
            Txt {
                visible: field.text.length === 0
                x: 54; anchors.verticalCenter: parent.verticalCenter
                text: root.busy ? "AUTHENTICATING…" : root.message !== "" ? root.message : "ENTER PASSPHRASE"
                numeric: true; font.pixelSize: 15
                color: root.failed ? Theme.danger : Theme.inkFaint
            }
            MouseArea { anchors.fill: parent; onClicked: field.forceActiveFocus() }
        }
        // status line
        Txt {
            x: 170; y: 242
            text: root.unlocking ? "ACCESS GRANTED // WELCOME BACK"
                : root.failed ? "ACCESS DENIED // ATTEMPT " + root.attempts
                : root.busy ? "VERIFYING WITH PAM…" : "ENTER TO AUTHENTICATE"
            numeric: true; font.pixelSize: 13; weight: Font.Bold
            color: root.unlocking ? Theme.ok : root.failed ? Theme.danger : Theme.inkSoft
        }
        // live meters along the bottom of the panel
        Row {
            x: 26; y: panel.height - 44
            spacing: 26
            Repeater {
                // [label, value, high is bad?]
                model: [
                    ["CPU", Stats.cpu, true], ["MEM", Stats.mem.pct, true],
                    ["PWR", Battery.available ? Battery.percent : 1, false],
                    ["NET", Network.connected ? Network.strength || 1 : 0, false]
                ]
                Row {
                    required property var modelData
                    spacing: 8
                    Txt { text: parent.modelData[0]; numeric: true; font.pixelSize: 10; color: Theme.inkSoft; anchors.verticalCenter: parent.verticalCenter }
                    SegBar {
                        width: 90; height: 6; segments: 12; value: parent.modelData[1]
                        warnAt: parent.modelData[2] ? 0.75 : 2; dangerAt: parent.modelData[2] ? 0.9 : 2
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }

    // Sentinel's note, if it has one
    Txt {
        visible: Settings.aiEnabled && Ai.briefing !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: panel.bottom; anchors.topMargin: 26
        width: Math.min(760, parent.width - 120)
        horizontalAlignment: Text.AlignHCenter
        text: "SENTINEL // " + Ai.briefing
        wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight
        font.pixelSize: 14
        color: Theme.inkSoft
    }

    // ACCESS GRANTED flash
    Rectangle {
        anchors.fill: parent
        color: Theme.hero
        opacity: root.unlocking ? 0.18 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 30
        text: "ROAMSA OVERCLOCK  //  DESIGNED & BUILT BY K S PANKAJ"
        numeric: true
        font.pixelSize: 11
        color: Theme.inkSoft
    }
}
