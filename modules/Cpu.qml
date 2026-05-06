import QtQuick
import Quickshell.Io

// --- CPU ---
Item {
    id: cpu
    width: 35

    property int targetHeight: 0
    height: targetHeight

    Process {
        id: btopProcess
        command: ["ghostty", "-e", "btop"]
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "white"
        opacity: cpuMouse.containsMouse ? 0.1 : 0.0
        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
    }

    Text {
        text: ""
        anchors.centerIn: parent
        font.family: Globals.iconFont
        font.pixelSize: 18
        color: Globals.foreground
    }

    MouseArea {
        id: cpuMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            btopProcess.running = false;
            btopProcess.running = true;
        }
    }
}
