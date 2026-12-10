pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property UPowerDevice dev: UPower.displayDevice
    readonly property bool available: !!dev && dev.isLaptopBattery
    readonly property real percent: available ? dev.percentage : 1
    readonly property bool charging: available && (dev.state === UPowerDeviceState.Charging || dev.state === UPowerDeviceState.FullyCharged || dev.state === UPowerDeviceState.PendingCharge)
    readonly property bool onBattery: UPower.onBattery
    readonly property bool low: available && !charging && percent < 0.15
    readonly property string timeLeft: {
        if (!available) return ""
        const s = charging ? dev.timeToFull : dev.timeToEmpty
        if (!s || s <= 0) return charging ? "Charging" : ""
        const h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60)
        return (h > 0 ? h + "h " : "") + m + "m " + (charging ? "to full" : "left")
    }

    readonly property var profiles: ["power-saver", "balanced", "performance"]
    readonly property string profile: PowerProfiles.profile === PowerProfile.PowerSaver ? "power-saver"
                                    : PowerProfiles.profile === PowerProfile.Performance ? "performance" : "balanced"
    function setProfile(p) {
        PowerProfiles.profile = p === "power-saver" ? PowerProfile.PowerSaver
                              : p === "performance" ? PowerProfile.Performance : PowerProfile.Balanced
    }
}
