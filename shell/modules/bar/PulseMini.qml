import QtQuick
import qs.config
import qs.components
import qs.services

// Three tiny live meters (CPU · RAM · GPU) in the bar. Click for Roamsa Pulse.
Item {
    id: root
    signal clicked()
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 34

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Repeater {
            model: [
                { label: "C", value: Stats.cpu, color: Theme.red },
                { label: "M", value: Stats.mem.pct, color: Theme.blue },
                { label: "G", value: Stats.gpu, color: Theme.yellow }
            ]
            Item {
                required property var modelData
                width: 12; height: 30
                Rectangle {
                    id: well
                    width: 12; height: 22
                    color: Theme.surfaceSunk
                    border.color: Theme.outline
                    border.width: 2
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        x: 2; width: 8
                        height: Math.max(1, (parent.height - 4) * Math.min(1, modelData.value))
                        color: modelData.color
                        Behavior on height { NumberAnimation { duration: Theme.med; easing.type: Easing.OutBack } }
                    }
                }
                Txt {
                    anchors.top: well.bottom
                    anchors.topMargin: -1
                    anchors.horizontalCenter: well.horizontalCenter
                    text: modelData.label
                    font.pixelSize: 9
                    weight: Font.Bold
                    color: Theme.inkSoft
                }
            }
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Stats.cpu * 100) + "%"
            numeric: true
            weight: Font.Bold
            font.pixelSize: Theme.size.sm
            width: 34
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
