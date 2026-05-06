import QtQuick
import Quickshell.Io

// --- UPDATES ---
Item {
    id: updatesWidget

    property int targetHeight: 0

    height: targetHeight
    width: updatesTextContainer.width

    property int updates: 0

    visible: updates > 0

    Timer {
        interval: 1800000
        running: true
        repeat: true
        onTriggered: updateProcess.running = true
    }

    Component.onCompleted: updateProcess.running = true

    Process {
        id: updateProcess
        command: ["update-check"]

        stdout: SplitParser {
            onRead: data => {
                try {
                    let json = JSON.parse(data);
                    updatesWidget.updates = parseInt(json.text);
                } catch (e) {
                    updatesWidget.updates = 0;
                }
            }
        }
    }

    Rectangle {
        id: updatesTextContainer
        anchors.centerIn: parent
        radius: 17
        height: parent.height
        width: textItem.implicitWidth + 20

        color: Globals.background

        Text {
            id: textItem
            anchors.centerIn: parent
            text: " " + updatesWidget.updates
            font.family: "CaskaydiaMono Nerd Font"
            font.pixelSize: 16
            color: Globals.foreground
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor

            onClicked: {
                updateRun.command = ["ghostty", "--class=local.floating", "-e", "update-perform"];
                updateRun.running = true;
            }
        }

        Process {
            id: updateRun
        }
    }
}
