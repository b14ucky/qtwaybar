import QtQuick
import Quickshell.Io

// --- ITEM ---
Item {
    id: battery
    width: 35
    property int targetHeight: 0
    height: targetHeight

    property int capacity: 100
    property string status: "Unknown"
    property bool isPlugged: false

    property var dischargingIcons: ["󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
    property var chargingIcons: ["󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]

    function getIcon() {
        let index = Math.floor(capacity / 10);
        if (index > 9)
            index = 9;
        if (index < 0)
            index = 0;

        if (status === "Charging") {
            return chargingIcons[index];
        }

        if (status === "Full" || isPlugged) {
            return (capacity >= 98) ? "󰂅" : "";
        }

        return dischargingIcons[index];
    }

    function getColor() {
        if (isPlugged || status === "Charging")
            return "#a6e3a1";
        if (capacity <= 10)
            return "#f38ba8";
        if (capacity <= 20)
            return "#fab387";
        return Globals.foreground;
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            batteryProcess.running = false;
            batteryProcess.running = true;
        }
    }

    Process {
        id: batteryProcess
        command: ["sh", "-c", "echo $(cat /sys/class/power_supply/BAT*/capacity | head -n 1),$(cat /sys/class/power_supply/BAT*/status | head -n 1),$(cat /sys/class/power_supply/AC*/online | head -n 1)"]
        stdout: SplitParser {
            onRead: data => {
                let parts = data.trim().split(",");
                if (parts.length >= 3) {
                    battery.capacity = parseInt(parts[0]);
                    battery.status = parts[1].trim();
                    battery.isPlugged = (parts[2].trim() === "1");
                }
            }
        }
    }

    Process {
        id: walkerProcess
        command: ["sh", "-c", "walker -t menus -m menus:power-profiles -N -n"]
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "white"
        opacity: batteryMouse.containsMouse ? 0.1 : 0.0
        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
    }

    Text {
        id: batteryIcon
        text: battery.getIcon()
        anchors.centerIn: parent
        font.family: Globals.iconFont
        font.pixelSize: 18
        color: battery.getColor()

        Behavior on color {
            ColorAnimation {
                duration: 250
            }
        }
        Behavior on text {
            SequentialAnimation {
                NumberAnimation {
                    target: batteryIcon
                    property: "opacity"
                    to: 0
                    duration: 50
                }
                PropertyAction {
                    target: batteryIcon
                    property: "text"
                }
                NumberAnimation {
                    target: batteryIcon
                    property: "opacity"
                    to: 1
                    duration: 50
                }
            }
        }
    }

    MouseArea {
        id: batteryMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            walkerProcess.running = false;
            walkerProcess.running = true;
        }
    }
}
