pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Left/right balance of the current output; BalanceWindow.qml draws it (the
// launcher's /balance). Remembered per device and applied when it connects.
//   The balance is a gain filter inside the PipeWire node, underneath the
//   volume: `wpctl set-volume` (the volume keys) sets both channels to the
//   same level, so ordinary channel volumes would be reset by every press.
//   qs ipc call balance toggle | close | set <dB>
Singleton {
    id: root

    property bool open: false
    function show() {
        Launcher.close()              // everything drops from the same spot under the bar
        Clipboard.close()
        Keybinds.close()
        Notifs.panelOpen = false
        open = true
    }
    function close() { open = false }

    // anything else opening closes this
    Connections {
        target: Notifs
        function onPanelOpenChanged() { if (Notifs.panelOpen) root.open = false }
    }
    Connections {
        target: Launcher
        function onOpenChanged() { if (Launcher.open) root.open = false }
    }
    Connections {
        target: Clipboard
        function onOpenChanged() { if (Clipboard.open) root.open = false }
    }
    Connections {
        target: Keybinds
        function onOpenChanged() { if (Keybinds.open) root.open = false }
    }

    IpcHandler {
        target: "balance"
        function toggle(): void { if (root.open) root.close(); else root.show() }
        function close(): void { root.close() }
        function set(db: real): void { root.set(db) }
    }

    // ---- the output ----
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [root.sink] }
    // headsets are mono while in a call: nothing to balance
    readonly property bool usable: (sink?.ready ?? false) && sink.audio?.channels.length === 2
    readonly property string device: sink?.description || sink?.name || "No output"

    // ---- the balance ----
    readonly property real range: 12      // dB each way
    readonly property real step: 0.5
    property var saved: ({})              // node name -> dB
    property bool loaded: false
    // negative: left louder, positive: right louder
    readonly property real db: usable ? saved[sink.name] ?? 0 : 0

    function set(v) {
        if (!usable || !loaded || isNaN(v)) return
        v = Math.max(-range, Math.min(range, Math.round(v / step) * step))
        if (v === db) return
        const s = Object.assign({}, saved)
        s[sink.name] = v                  // 0 is kept too, so it gets applied
        saved = s
        save.restart()
        apply()
    }
    function nudge(steps) { set(db + steps * step) }

    // ---- applying it ----
    // a (re)connected device is a new node without the filter
    readonly property int node: usable && loaded ? sink.id : 0
    onNodeChanged: if (node && saved[sink.name] !== undefined) apply()

    // one pw-cli at a time: while dragging, the newest value goes out when
    // the previous one is done
    property bool pending: false
    function apply() {
        if (setter.running) { pending = true; return }
        if (!node) return
        // the quieter side is turned down, so nothing can clip
        const gain = side => Math.pow(10, Math.min(0, side) / 20).toFixed(4)
        const filter = (name, mult) =>
            `{ type = builtin name = ${name} label = linear control = { Mult = ${mult} Add = 0.0 } }`
        const graph = `{ nodes = [ ${filter("left", gain(-db))} ${filter("right", gain(db))} ]`
            + ` inputs = [ "left:In" "right:In" ] outputs = [ "left:Out" "right:Out" ] }`
        setter.command = ["pw-cli", "set-param", String(node), "Props",
                          JSON.stringify({ params: ["audioconvert.filter-graph.0", graph] })]
        setter.running = true
    }
    Process {
        id: setter
        onExited: code => {
            if (code !== 0) console.warn("balance: pw-cli exited with", code)
            if (root.pending) { root.pending = false; root.apply() }
        }
    }

    // ---- saved outside the repo (~/.local/state/quickshell/...) ----
    Timer { id: save; interval: 400; onTriggered: file.setText(JSON.stringify(root.saved)) }
    FileView {
        id: file
        path: Quickshell.statePath("balance.json")
        printErrors: false                // missing until the first change
        onLoaded: {
            try { root.saved = JSON.parse(text()) } catch (e) { root.saved = {} }
            root.loaded = true
        }
        onLoadFailed: root.loaded = true
    }
}
