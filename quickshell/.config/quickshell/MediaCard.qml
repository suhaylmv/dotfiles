import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

// What's playing (any MPRIS player: Spotify, browsers, mpv...).
// One row: art | title + artist (centered) | previous, play/pause, next.
// When 2+ players are open, compact player pills appear below (wheel also switches).
Rectangle {
    id: card
    // the same player as the bar (Media.qml)
    readonly property var player: Media.player
    readonly property bool multi: Media.list.length > 1

    implicitHeight: player !== null ? col.implicitHeight + 24 : 84
    radius: 24
    color: Theme.surface

    WheelHandler {
        enabled: card.multi
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real acc: 0
        onWheel: e => {
            acc += e.angleDelta.y !== 0 ? -e.angleDelta.y : e.angleDelta.x
            while (Math.abs(acc) >= 120) {
                Media.cycle(acc > 0 ? 1 : -1)
                acc -= acc > 0 ? 120 : -120
            }
        }
    }

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 14
        anchors.topMargin: 12
        anchors.bottomMargin: 12
        spacing: 8
        visible: card.player !== null

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ClippingRectangle {
                Layout.preferredWidth: 60
                Layout.preferredHeight: 60
                Layout.alignment: Qt.AlignVCenter
                radius: 14
                color: Theme.overlay
                Image {
                    anchors.fill: parent
                    source: card.player?.trackArtUrl ?? ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 152
                    sourceSize.height: 152
                }
                Glyph {
                    anchors.centerIn: parent
                    visible: !(card.player?.trackArtUrl)
                    text: Icons.music
                    size: 28
                    color: Theme.muted
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 1
                Text {
                    Layout.fillWidth: true
                    text: card.player?.trackTitle || card.player?.identity || ""
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: Theme.fgStrong
                }
                Text {
                    Layout.fillWidth: true
                    text: card.player?.trackArtist || card.player?.identity || ""
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: 12
                    color: Theme.muted
                }
            }

            // previous, play/pause, next
            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 4
                Repeater {
                    model: [
                        { icon: Icons.previous, main: false, act: () => card.player.previous(), ok: card.player?.canGoPrevious },
                        { icon: card.player?.isPlaying ? Icons.pause : Icons.play, main: true, act: () => card.player.togglePlaying(), ok: card.player?.canTogglePlaying },
                        { icon: Icons.next, main: false, act: () => card.player.next(), ok: card.player?.canGoNext }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        implicitWidth: modelData.main ? 38 : 30
                        implicitHeight: implicitWidth
                        radius: width / 2
                        opacity: modelData.ok ? 1 : 0.4
                        color: modelData.main ? Theme.accent : (btn.containsMouse ? Theme.overlay : "transparent")
                        Glyph {
                            anchors.centerIn: parent
                            text: modelData.icon
                            size: modelData.main ? 20 : 18
                            color: modelData.main ? Theme.textOnAccent : Theme.fg
                        }
                        MouseArea {
                            id: btn
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (modelData.ok) modelData.act()
                        }
                    }
                }
            }
        }

        // player switcher pills (only when 2+ players are active)
        RowLayout {
            visible: card.multi
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: Media.list
                delegate: Rectangle {
                    id: pill
                    required property var modelData
                    readonly property bool active: modelData === card.player
                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: 12
                    color: active ? Theme.overlay : (pillMouse.containsMouse ? Qt.alpha(Theme.overlay, 0.5) : "transparent")
                    Behavior on color { ColorAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 5

                        Glyph {
                            text: pill.modelData.isPlaying ? Icons.music : Icons.pause
                            size: 11
                            color: pill.modelData.isPlaying ? Theme.accent : Theme.muted
                        }
                        Text {
                            Layout.fillWidth: true
                            text: pill.modelData.identity || "Player"
                            elide: Text.ElideRight
                            font.family: Theme.font
                            font.pixelSize: 11
                            font.weight: pill.active ? Font.DemiBold : Font.Medium
                            color: pill.active ? Theme.fgStrong : Theme.muted
                        }
                    }

                    MouseArea {
                        id: pillMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Media.select(pill.modelData)
                    }
                }
            }
        }
    }

    // nothing playing
    Row {
        anchors.centerIn: parent
        spacing: 10
        visible: card.player === null
        Glyph { text: Icons.music; size: 20; color: Theme.muted }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Nothing playing"
            font.family: Theme.font
            font.pixelSize: 13
            color: Theme.muted
        }
    }
}
