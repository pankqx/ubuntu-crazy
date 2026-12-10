pragma Singleton
import QtQuick
QtObject {
    signal arrived(var notification)
    property var history: [
        { appName: "GitHub", summary: "pankqx/ubuntu-crazy", body: "3 new commits pushed to main", urgency: 1, appIcon: "", image: "" },
        { appName: "Placement Cell", summary: "Intellipaat drive — round 2", body: "Shortlist is out. Check the portal before 5 PM.", urgency: 2, appIcon: "", image: "" },
        { appName: "Roamsa", summary: "Theme switched to Albers", body: "Squares that change colour beside each other.", urgency: 0, appIcon: "", image: "" }
    ]
    property var popups: [history[0], history[1]]
    property var popupModel: popups
    property int count: history.length
    function dismiss(n) {}
    function hidePopup(n) {}
    function clearAll() {}
}
