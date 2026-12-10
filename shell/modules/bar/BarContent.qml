import QtQuick
import qs.config
import qs.components
import qs.services

// The top bar: three floating islands instead of one long strip.
//   [ ■●▲  ○ ■ ▲ ◗ ◔ ]        [ 10 ●■ 24  WED 10 DEC ]        [ ▮▮▮ 37% │ tray │ wifi bt vol 78% bell ]
Item {
    id: root
    property var window: null
    implicitHeight: Theme.barHeight + Theme.lift

    readonly property int pad: Settings.gaps

    // ── left: logo + workspaces ─────────────────────────────────────────────
    Island {
        id: left
        x: root.pad
        y: 6
        height: Theme.barHeight - 4
        width: leftRow.implicitWidth + 22 + lift
        Row {
            id: leftRow
            anchors.verticalCenter: parent.verticalCenter
            x: 10
            spacing: 8
            LogoButton {
                anchors.verticalCenter: parent.verticalCenter
                open: Panels.isOpen("launcher")
                onClicked: Panels.toggle("launcher")
            }
            Rectangle { width: 3; height: 24; color: Theme.outline; anchors.verticalCenter: parent.verticalCenter }
            WorkspaceStrip { anchors.verticalCenter: parent.verticalCenter }
        }
    }

    // ── window title in a small tag, only when something is focused ───────
    Island {
        id: titleTag
        anchors.left: left.right
        anchors.leftMargin: root.pad
        y: 10
        height: 36
        lift: 3
        outline: 2
        visible: Compositor.activeTitle !== "" && width > 90
        width: Math.min(titleText.implicitWidth + 28, center.x - x - root.pad * 2)
        Row {
            anchors.verticalCenter: parent.verticalCenter
            x: 10
            spacing: 8
            Geo { width: 10; height: 10; kind: "circle"; fill: Theme.hero; anchors.verticalCenter: parent.verticalCenter }
            Txt {
                id: titleText
                width: Math.min(implicitWidth, titleTag.width - 40)
                text: Compositor.activeTitle
                font.pixelSize: Theme.size.sm
                weight: Font.Medium
            }
        }
    }

    // ── centre: clock ──────────────────────────────────────────────────────
    Island {
        id: center
        anchors.horizontalCenter: parent.horizontalCenter
        y: 6
        height: Theme.barHeight - 4
        width: clock.implicitWidth + lift
        color: Theme.surface
        ClockBlock {
            id: clock
            anchors.centerIn: parent
            onClicked: Panels.toggle("control")
        }
        // a yellow quarter-circle tucked in the corner, because Bauhaus
        Geo {
            kind: "quarter"
            width: 14; height: 14
            x: parent.width - width - 6
            y: 3
            rotation: 90
            fill: Theme.yellow
        }
    }

    // ── right: pulse · tray · status · control ─────────────────────────────
    Island {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: root.pad
        y: 6
        height: Theme.barHeight - 4
        width: rightRow.implicitWidth + 16 + lift
        Row {
            id: rightRow
            anchors.verticalCenter: parent.verticalCenter
            x: 8
            spacing: 6
            PulseMini {
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Panels.monitor = !Panels.monitor
            }
            Rectangle { width: 3; height: 24; color: Theme.outline; anchors.verticalCenter: parent.verticalCenter }
            TrayStrip {
                anchors.verticalCenter: parent.verticalCenter
                window: root.window
            }
            StatusCluster {
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Panels.toggle("control")
            }
            CircleButton {
                anchors.verticalCenter: parent.verticalCenter
                diameter: 32
                icon: "power"
                active: Panels.isOpen("power")
                activeColor: Theme.red
                onClicked: Panels.toggle("power")
            }
        }
    }
}
