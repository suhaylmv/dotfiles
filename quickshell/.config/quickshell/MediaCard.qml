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
        anchors.margins: 12
        spacing: 12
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

        // player switcher segmented bar (only when 2+ players are active)
        Rectangle {
            visible: card.multi
            Layout.fillWidth: true
            implicitHeight: 34
            radius: 14
            color: Theme.bg

            RowLayout {
                anchors.fill: parent
                anchors.margins: 3
                spacing: 4

                Repeater {
                    model: Media.list
                    delegate: Rectangle {
                        id: pill
                        required property var modelData
                        readonly property bool active: modelData === card.player
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1   // equal widths regardless of label length
                        Layout.fillHeight: true
                        radius: 11
                        color: active ? Theme.overlay : (pillMouse.containsMouse ? Qt.alpha(Theme.overlay, 0.45) : "transparent")
                        Behavior on color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 6

                            Item { Layout.fillWidth: true }
                            Glyph {
                                text: pill.modelData.isPlaying ? Icons.music : Icons.pause
                                size: 12
                                color: pill.modelData.isPlaying ? Theme.accent : Theme.muted
                            }
                            Text {
                                Layout.maximumWidth: Math.max(0, pill.width - 38)
                                text: pill.modelData.identity || "Player"
                                elide: Text.ElideRight
                                font.family: Theme.font
                                font.pixelSize: 12
                                font.weight: pill.active ? Font.DemiBold : Font.Medium
                                color: pill.active ? Theme.fgStrong : Theme.muted
                            }
                            Item { Layout.fillWidth: true }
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
