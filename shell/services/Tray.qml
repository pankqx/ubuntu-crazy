pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// App tray icons (Discord, Steam, nm-applet...) via StatusNotifierItem.
Singleton {
    readonly property var items: SystemTray.items.values
}
