import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Left/right balance (the launcher's /balance): drops down under the bar like
// the launcher. Drag toward the ear that should be louder; Left/Right (or h/l)
// and the wheel nudge by 0.5 dB, 0 resets, Esc or Enter closes.
// Logic: Balance.qml.
PanelWindow {
    id: win
    visible: pop.live                 // stays up while it animates closed
    anchors.top: true                 // only top: centered horizontally
    margins.top: 8                    // same spot as the panel and the launcher
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    implicitWidth: 420
    implicitHeight: card.height
    color: "transparent"
    // while closing: clicks go through and keys go back to the windows
    mask: Region { item: Balance.open ? card : null }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-balance"
    WlrLayershell.keyboardFocus: Balance.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property int pad: 16

    // the grab waits for the open animation: overlapping with the launcher's,
    // which is just ending, it would lose the keyboard to the window below
    property bool settled: false
    HyprlandFocusGrab {
        active: Balance.open && win.settled
        windows: [win]
        onCleared: Balance.close()
    }

    // on open (also when reopened while still closing)
    readonly property bool shown: Balance.open
    onShownChanged: {
        settled = false
        if (shown) keys.forceActiveFocus()
    }

    Item {
        id: keys
        focus: true
        Keys.onPressed: e => {
            const k = e.key
            if (k === Qt.Key_Escape || k === Qt.Key_Return || k === Qt.Key_Enter) Balance.close()
            else if (k === Qt.Key_Left || k === Qt.Key_H) Balance.nudge(-1)
            else if (k === Qt.Key_Right || k === Qt.Key_L) Balance.nudge(1)
            else if (k === Qt.Key_0) Balance.set(0)
            else return
            e.accepted = true
        }
    }

    Pop {
        id: pop
        shown: Balance.open
        target: card
        onOpened: win.settled = true

        Surface {
            id: card
            width: win.width
            height: track.y + track.height + win.pad
            radius: 23 + win.pad                 // slider radius + padding

            // ---- device and current balance ----
            Glyph {
                id: icon
                x: win.pad + 13                  // centered over the slider's round end
                anchors.verticalCenter: labels.verticalCenter
                text: Icons.headphones
                size: 20
                color: Theme.accent
            }
            Column {
                id: labels
                anchors.left: icon.right
                anchors.leftMargin: 12
                anchors.right: reset.left
                anchors.rightMargin: 12
                y: win.pad
                spacing: 2
                Text {
                    width: parent.width
                    text: Balance.device
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Theme.fgStrong
                }
                Text {
                    width: parent.width
                    text: !Balance.usable ? "Needs a stereo output"
                        : Balance.db === 0 ? "Centered"
                        : (Balance.db < 0 ? "Left" : "Right") + " louder by " + Math.abs(Balance.db) + " dB"
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: 12
                    color: Theme.muted
                }
            }
            Rectangle {
                id: reset
                anchors.right: parent.right
                anchors.rightMargin: win.pad
                anchors.verticalCenter: labels.verticalCenter
                visible: Balance.db !== 0
                width: resetText.implicitWidth + 24
                height: 28
                radius: 14
                color: resetMouse.containsMouse ? Theme.overlay : Theme.surface
                Text {
                    id: resetText
                    anchors.centerIn: parent
                    text: "Reset"
                    font.family: Theme.font
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: resetMouse.containsMouse ? Theme.fgStrong : Theme.muted
                }
                MouseArea {
                    id: resetMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Balance.set(0)
                }
            }

            // ---- slider: PillSlider's look, but filled from the center ----
            Rectangle {
                id: track
                x: win.pad
                y: labels.y + labels.height + 14
                width: parent.width - win.pad * 2
                height: 46
                radius: height / 2
                color: Theme.surface
                opacity: Balance.usable ? 1 : 0.5

                readonly property real mid: width / 2
                readonly property real travel: (width - height) / 2
                // animated, so the fill's two edges can't drift apart
                property real knob: Balance.db / Balance.range * travel
                Behavior on knob { enabled: !mouse.pressed; NumberAnimation { duration: 120 } }

                Rectangle {
                    // a circle when centered, stretching toward the louder side
                    x: track.mid - height / 2 + Math.min(0, track.knob)
                    width: height + Math.abs(track.knob)
                    height: parent.height
                    radius: height / 2
                    color: Balance.db === 0 ? Theme.muted : Theme.accent
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Rectangle {
                    // grip
                    x: track.mid + track.knob - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: 4
                    height: 18
                    radius: 2
                    color: Theme.textOnAccent
                }

                Repeater {
                    model: ["L", "R"]
                    delegate: Text {
                        required property string modelData
                        required property int index
                        readonly property bool isLeft: index === 0
                        // fades as the grip gets to it
                        readonly property real gap: track.travel - (isLeft ? -track.knob : track.knob)
                        x: isLeft ? 20 : track.width - width - 20
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: Math.max(0, Math.min(1, (gap - 20) / 20))
                        text: modelData
                        font.family: Theme.font
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.muted
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    enabled: Balance.usable
                    cursorShape: Qt.PointingHandCursor
                    function drag(x) { Balance.set((x - track.mid) / track.travel * Balance.range) }
                    onPressed: e => drag(e.x)
                    onPositionChanged: e => drag(e.x)
                    onWheel: w => Balance.nudge(w.angleDelta.y > 0 ? 1 : -1)
                }
            }
        }
    }
}
