pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Night light (warm screen) through hyprsunset, which Hyprland autostarts.
// Quickshell keeps the state and runs the schedule, because hyprsunset can't
// report whether it's on. The schedule ramps smoothly over `rampMinutes` at
// start/end, and manual toggles fade over `fadeMs` (lasting until the next
// scheduled transition). Right-click the tile to edit this file.
Singleton {
    id: root

    // ================= settings (saved changes apply right away) =================
    property bool   scheduled:   true      // false: only on/off by hand
    property string startsAt:    "23:00"   // 24-hour clock (11:00 PM)
    property string endsAt:      "06:00"
    property int    temperature: 4500      // Kelvin: lower is warmer/redder (6500 is neutral)
    property int    rampMinutes: 30        // gradual schedule ramp at start and end (0 = instant)
    property int    fadeMs:      1200      // smooth fade for manual toggles (0 = instant)
    // ===============================================================================

    readonly property int neutral: 6500    // D65 white point (matches hyprsunset identity)
    property bool active: false
    property real currentTemp: neutral
    property var  lastWindow: null         // was "now" inside the schedule at the last check
    property bool manual: false            // user toggled inside/outside the current window

    function minutes(hhmm) {
        const parts = hhmm.split(":")
        return parseInt(parts[0]) * 60 + parseInt(parts[1])
    }
    // 0 outside the window, ramps 0->1 over rampMinutes at start, 1->0 at end
    function scheduleStrength(d) {
        const a = minutes(startsAt), b = minutes(endsAt)
        const len = (b - a + 1440) % 1440
        if (len === 0) return 0
        const now = d.getHours() * 60 + d.getMinutes() + d.getSeconds() / 60
        const elapsed = (now - a + 1440) % 1440
        if (elapsed >= len) return 0
        const ramp = Math.min(rampMinutes, len / 2)
        if (ramp <= 0) return 1
        return Math.min(1, elapsed / ramp, (len - elapsed) / ramp)
    }

    function applyTemp(k, identity) {
        currentTemp = k
        Quickshell.execDetached(identity ? ["hyprctl", "hyprsunset", "identity"]
                                         : ["hyprctl", "hyprsunset", "temperature", String(Math.round(k))])
    }

    // ---- smooth fade (manual toggles & large jumps like login mid-window) ----
    property real fadeFrom: neutral
    property real fadeTo: neutral
    property bool fadeIdentity: false
    property int  fadeStep: 0
    property int  fadeSteps: 1

    function transitionTo(target, identity) {
        if (fadeMs <= 0 || Math.abs(target - currentTemp) < 25) {
            fader.stop()
            applyTemp(target, identity)
            return
        }
        fadeFrom = currentTemp
        fadeTo = target
        fadeIdentity = identity
        fadeStep = 0
        fadeSteps = Math.max(1, Math.round(fadeMs / fader.interval))
        fader.restart()
    }

    Timer {
        id: fader
        interval: 50
        repeat: true
        onTriggered: {
            root.fadeStep++
            const t = Math.min(1, root.fadeStep / root.fadeSteps)
            const eased = t * t * (3 - 2 * t)
            const done = t >= 1
            root.applyTemp(root.fadeFrom + (root.fadeTo - root.fadeFrom) * eased, done && root.fadeIdentity)
            if (done) stop()
        }
    }

    function set(on) {
        manual = true
        active = on
        transitionTo(on ? temperature : neutral, !on)
    }
    function toggle() { set(!active) }

    function check() {
        const s = scheduleStrength(new Date())
        const inWin = s > 0
        if (scheduled) {
            if (lastWindow !== null && inWin !== lastWindow) manual = false
            if (!manual) {
                active = inWin
                if (!inWin) {
                    if (currentTemp < neutral - 1 || fader.running) transitionTo(neutral, true)
                } else {
                    const target = Math.round(neutral - s * (neutral - temperature))
                    if (Math.abs(target - currentTemp) > 150) transitionTo(target, false)
                    else if (!fader.running && Math.abs(target - currentTemp) >= 20) applyTemp(target, false)
                }
            }
        }
        lastWindow = inWin
    }

    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.check() }
    // first check a few seconds after login, once hyprsunset is up
    Timer { interval: 3000; running: true; onTriggered: root.check() }
    // a new warmth while it's on applies smoothly right away
    onTemperatureChanged: if (active) transitionTo(temperature, false)

    IpcHandler {
        target: "nightlight"
        function toggle(): void { root.toggle() }
        function on(): void { root.set(true) }
        function off(): void { root.set(false) }
    }
}
