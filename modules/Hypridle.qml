import QtQuick
import Quickshell.Io

// --- HYPRIDLE ---
Item {
    id: hypridle
    width: 35
    property int targetHeight: 0
    height: targetHeight

    property string status: "active"

    function parseHypridle(data) {
        let cleanData = data.trim();
        try {
            let startIdx = cleanData.indexOf('{');
            let endIdx = cleanData.lastIndexOf('}');

            if (startIdx !== -1 && endIdx !== -1) {
                let jsonString = cleanData.substring(startIdx, endIdx + 1);
                let json = JSON.parse(jsonString);
                hypridle.status = json.class === "active" ? "active" : "notactive";
            }
        } catch (e) {
            console.log("Błąd parsowania: " + e);
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            statusProcess.running = false;
            statusProcess.running = true;
        }
    }

    Process {
        id: statusProcess
        command: ["hypridle-toggle", "status"]
        stdout: SplitParser {
            onRead: data => hypridle.parseHypridle(data)
        }
    }

    Process {
        id: toggleProcess
        command: ["hypridle-toggle", "toggle"]
        stdout: SplitParser {
            onRead: data => hypridle.parseHypridle(data)
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "white"
        opacity: hypridleMouse.containsMouse ? 0.1 : 0.0

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }
    }

    Text {
        id: lockIcon
        text: hypridle.status === "active" ? "" : ""

        anchors.centerIn: parent
        font.family: Globals.iconFont
        font.pixelSize: 18

        color: hypridle.status === "active" ? Globals.foreground : "#ff5555"

        Behavior on color {
            ColorAnimation {
                duration: 150
            }
        }

        Behavior on text {
            SequentialAnimation {
                NumberAnimation {
                    target: lockIcon
                    property: "opacity"
                    to: 0
                    duration: 50
                }
                PropertyAction {
                    target: lockIcon
                    property: "text"
                }
                NumberAnimation {
                    target: lockIcon
                    property: "opacity"
                    to: 1
                    duration: 50
                }
            }
        }
    }

    MouseArea {
        id: hypridleMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            toggleProcess.running = false;
            toggleProcess.running = true;
        }
    }
}
