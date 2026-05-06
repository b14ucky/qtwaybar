import QtQuick
import Quickshell.Io

Rectangle {
    id: volumeRoot

    property int targetHeight: 0
    height: targetHeight
    width: volumeRow.implicitWidth + 24
    color: Globals.background
    radius: 17

    property int volLevel: 0
    property bool volMuted: false

    function updateStatus() {
        statusFetcher.running = false;
        statusFetcher.running = true;
    }

    Process {
        id: statusFetcher
        command: ["sh", "-c", "echo $(pamixer --get-volume) $(pamixer --get-mute)"]
        stdout: SplitParser {
            onRead: data => {
                let parts = data.trim().split(" ");
                if (parts.length >= 2) {
                    volumeRoot.volLevel = parseInt(parts[0]);
                    volumeRoot.volMuted = (parts[1] === "true");
                }
            }
        }
    }

    Process {
        id: volumeListener
        command: ["pactl", "subscribe"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                if (data.includes("sink")) {
                    volumeRoot.updateStatus();
                }
            }
        }
    }

    Component.onCompleted: volumeRoot.updateStatus()

    Process {
        id: toggleMute
        command: ["swayosd-client", "--output-volume", "mute-toggle"]
    }
    Process {
        id: openMixer
        command: ["ghostty", "--class=local.wiremix", "-e", "wiremix"]
    }

    Row {
        id: volumeRow
        anchors.centerIn: parent
        spacing: 10

        Text {
            text: {
                if (volumeRoot.volMuted)
                    return "";
                if (volumeRoot.volLevel <= 0)
                    return "";
                if (volumeRoot.volLevel < 50)
                    return "";
                return "";
            }
            font.family: Globals.iconFont
            font.pixelSize: 18
            color: volumeRoot.volMuted ? "#ff5555" : Globals.foreground
            anchors.verticalCenter: parent.verticalCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    toggleMute.running = false;
                    toggleMute.running = true;
                }
            }
        }

        Text {
            text: volumeRoot.volLevel + "%"
            font.family: Globals.fontFamily
            font.pixelSize: 14
            color: volumeRoot.volMuted ? "#666666" : Globals.foreground
            anchors.verticalCenter: parent.verticalCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    openMixer.running = false;
                    openMixer.running = true;
                }
            }
        }
    }
}
