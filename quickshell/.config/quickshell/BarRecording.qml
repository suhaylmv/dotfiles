import QtQuick

// Red pill while the screen is being recorded: a pulsing dot and the elapsed
// time. On hover the dot becomes a stop square; click stops the recording.
Item {
    id: root
    readonly property bool shown: Recording.active

    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity {
        NumberAnimation { duration: root.shown ? Motion.openMs : Motion.closeMs; easing.type: Easing.OutCubic }
    }
    implicitWidth: pill.width + 14
    implicitHeight: parent ? parent.height : 38

    Rectangle {
        id: pill
        anchors.centerIn: parent
        width: row.implicitWidth + 20
        height: 24
        radius: height / 2
        color: Qt.alpha(Theme.red, mouse.containsMouse ? 0.28 : 0.16)
        Behavior on color { ColorAnimation { duration: 120 } }

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 7

            Rectangle {
                id: dot
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 8
                radius: mouse.containsMouse ? 2 : 4
                color: Theme.red
                Behavior on radius { NumberAnimation { duration: 120 } }

                SequentialAnimation on opacity {
                    running: root.shown && !mouse.containsMouse
                    loops: Animation.Infinite
                    onStopped: dot.opacity = 1
                    NumberAnimation { to: 0.35; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Recording.label
                font.family: Theme.font
                font.pixelSize: 13
                font.weight: Font.Bold
                font.features: { "tnum": 1 }    // equal-width digits, so the pill doesn't jitter
                color: Theme.red
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.shown
        hoverEnabled: true
        onClicked: Recording.stop()
    }

    BarTooltip { target: root; hovered: mouse.containsMouse && root.shown; text: "Stop recording" }
}
