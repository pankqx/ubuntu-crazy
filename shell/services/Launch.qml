pragma Singleton
import QtQuick
import Quickshell

// Small helpers for "do something outside the shell".
Singleton {
    function copy(text) { Quickshell.execDetached(["wl-copy", String(text)]) }
    function url(u) { Quickshell.execDetached(["xdg-open", u]) }
    function terminal(cmd) { Quickshell.execDetached(["kitty", "--hold", "sh", "-c", cmd]) }
    function run(cmd) { Quickshell.execDetached(["sh", "-c", cmd]) }
}
