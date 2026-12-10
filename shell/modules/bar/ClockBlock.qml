import QtQuick
import qs.config
import qs.components

// "10:24" in heavy Jost. The colon is two little shapes that swap every second
// (circle ↔ square), so the clock visibly breathes.
Item {
    id: root
    signal clicked()
    implicitWidth: row.implicitWidth + 44
    implicitHeight: 34

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: 14
        spacing: 6

        Txt {
            text: Time.hh
            weight: Font.Bold
            font.pixelSize: 22
            anchors.verticalCenter: parent.verticalCenter
        }
        Column {
            spacing: 4
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 2
                Geo {
                    required property int index
                    width: 6; height: 6
                    kind: (Time.seconds + index) % 2 === 0 ? "circle" : "square"
                    fill: index === 0 ? Theme.red : Theme.blue
                }
            }
        }
        Txt {
            text: Time.mm
            weight: Font.Bold
            font.pixelSize: 22
            anchors.verticalCenter: parent.verticalCenter
        }
        Txt {
            visible: Time.ampm !== ""
            text: Time.ampm
            weight: Font.DemiBold
            font.pixelSize: Theme.size.xs
            color: Theme.inkSoft
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 3
        }
        Rectangle { width: 3; height: 22; color: Theme.outline; anchors.verticalCenter: parent.verticalCenter }
        Txt {
            text: Time.shortDate
            caps: true
            weight: Font.DemiBold
            font.pixelSize: Theme.size.sm
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
