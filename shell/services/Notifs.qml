pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// Roamsa is the notification daemon. Every app notification lands here, pops
// up as a toast (unless Do Not Disturb is on) and stays in the history.
Singleton {
    id: root

    readonly property var history: server.trackedNotifications.values
    property var popups: []
    readonly property int count: history.length
    // diffing model, so existing toasts keep their state when a new one arrives
    readonly property ScriptModel popupModel: ScriptModel { values: root.popups }
    signal arrived(var notification)

    function dismiss(n) { popups = popups.filter(p => p !== n); n.dismiss() }
    function hidePopup(n) { popups = popups.filter(p => p !== n) }
    function clearAll() { for (const n of history.slice()) n.dismiss(); popups = [] }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true
            // if the app withdraws it, take the toast down too
            n.closed.connect(() => root.hidePopup(n))
            root.arrived(n)
            if (!Settings.dnd || n.urgency === NotificationUrgency.Critical) {
                root.popups = [n].concat(root.popups).slice(0, 4)
            }
        }
    }
}
