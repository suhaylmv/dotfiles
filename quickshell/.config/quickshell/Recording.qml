pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen recording state for the bar. ~/.local/bin/record writes the start
// time to a file and calls `reload`; a file, so it survives Quickshell reloads.
Singleton {
    id: root

    property real startedAt: 0          // ms since epoch, 0 = not recording
    readonly property bool active: startedAt > 0
    property int elapsed: 0             // seconds

    readonly property string label: {
        const pad = n => String(n).padStart(2, "0")
        const h = Math.floor(elapsed / 3600), m = Math.floor(elapsed / 60) % 60
        return (h > 0 ? h + ":" + pad(m) : m) + ":" + pad(elapsed % 60)
    }

    function stop() { Quickshell.execDetached(["sh", "-c", "~/.local/bin/record stop"]) }
    function tick() { elapsed = Math.max(0, Math.floor((Date.now() - startedAt) / 1000)) }

    FileView {
        id: file
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/record-started"
        printErrors: false              // missing = not recording
        onLoaded: {
            root.startedAt = Number(text()) || 0
            if (root.active) root.tick()
        }
        onLoadFailed: root.startedAt = 0
    }

    Timer {
        running: root.active
        interval: 250                   // so a second never shows late or gets skipped
        repeat: true
        onTriggered: root.tick()
    }

    IpcHandler {
        target: "recording"
        function reload(): void { file.reload() }
    }
}
