pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// Which MPRIS player the bar, the panel's media card, and the media keybinds
// control: an explicitly selected player (when 2+ are open), else the one
// playing, else the last one that played, else the first that isn't stopped.
//   qs ipc call media playPause | next | previous | cycle | prevPlayer
Singleton {
    id: root

    readonly property var players: Mpris.players.values
    property var selected: null
    property var last: null
    property int rev: 0               // bumps on playbackState/title changes to keep `list` reactive

    // players with active media (or a loaded track); falls back to all players
    readonly property var list: {
        void rev
        const active = players.filter(p => p.playbackState !== MprisPlaybackState.Stopped || Boolean(p.trackTitle))
        return active.length > 0 ? active : players
    }

    readonly property var player: (selected && list.includes(selected)) ? selected
        : players.find(p => p.isPlaying)
        ?? (players.includes(last) ? last : null)
        ?? players.find(p => p.playbackState !== MprisPlaybackState.Stopped)
        ?? players[0] ?? null

    readonly property int index: player ? list.indexOf(player) : -1

    // return to automatic selection once only one player remains or the selected one closes
    onListChanged: {
        if (selected && (list.length <= 1 || !list.includes(selected)))
            selected = null
    }

    function select(p) {
        if (!p || !list.includes(p)) return
        selected = list.length > 1 ? p : null
    }

    function cycle(step) {
        const l = list
        if (l.length < 2) return
        const i = l.indexOf(player)
        const nextIdx = ((i < 0 ? 0 : i) + (step % l.length) + l.length) % l.length
        selected = l[nextIdx]
    }

    function playPause() { if (player?.canTogglePlaying) player.togglePlaying() }
    function next()      { if (player?.canGoNext) player.next() }
    function previous()  { if (player?.canGoPrevious) player.previous() }

    IpcHandler {
        target: "media"
        function playPause(): void  { root.playPause() }
        function next(): void       { root.next() }
        function previous(): void   { root.previous() }
        function cycle(): void      { root.cycle(1) }
        function prevPlayer(): void { root.cycle(-1) }
    }

    // remember whichever started playing last, and refresh `list` on state changes
    Instantiator {
        model: Mpris.players
        delegate: Connections {
            required property var modelData
            target: modelData
            function onIsPlayingChanged() { if (modelData.isPlaying) root.last = modelData }
            function onPlaybackStateChanged() { root.rev++ }
            function onTrackTitleChanged() { root.rev++ }
        }
    }
}
