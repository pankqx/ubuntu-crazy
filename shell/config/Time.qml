pragma Singleton
import QtQuick
import Quickshell

// One shared clock for the whole shell.
Singleton {
    id: root

    property date now: new Date()
    readonly property int hours: now.getHours()
    readonly property int minutes: now.getMinutes()
    readonly property int seconds: now.getSeconds()

    readonly property string hhmm: {
        let h = hours
        if (!Settings.clock24) { h = h % 12; if (h === 0) h = 12 }
        return (Settings.clock24 && h < 10 ? "0" : "") + h + ":" + (minutes < 10 ? "0" : "") + minutes
    }
    readonly property string hh: hhmm.split(":")[0]
    readonly property string mm: hhmm.split(":")[1]
    readonly property string ampm: Settings.clock24 ? "" : (hours < 12 ? "AM" : "PM")
    readonly property string weekday: Qt.formatDate(now, "dddd")
    readonly property string dayMonth: Qt.formatDate(now, "d MMMM")
    readonly property string shortDate: Qt.formatDate(now, "ddd d MMM")

    readonly property string greeting: {
        if (hours < 5)  return "Still up"
        if (hours < 12) return "Good morning"
        if (hours < 17) return "Good afternoon"
        if (hours < 21) return "Good evening"
        return "Good night"
    }

    property Timer ticker: Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }
}
