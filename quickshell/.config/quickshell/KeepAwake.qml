pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Keep awake (caffeine): inhibits Wayland idle via IdleInhibitor in Bar.qml
// so hypridle won't dim, turn off, or lock the screen while active.
Singleton {
    id: root

    property alias active: persist.active
    function toggle() { active = !active }

    // survives Quickshell hot-reloads; resets to false on fresh login
    PersistentProperties {
        id: persist
        reloadableId: "keepawake"
        property bool active: false
    }

    IpcHandler {
        target: "awake"
        function toggle(): void { root.toggle() }
        function on(): void { root.active = true }
        function off(): void { root.active = false }
    }
}
