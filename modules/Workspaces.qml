pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland

// --- WORKSPACES ---
Rectangle {
    id: workspacesContainer
    color: Globals.background
    radius: 17

    width: 168 + 25
    height: 35
    clip: true

    Item {
        width: 168
        height: 20
        anchors.centerIn: parent

        Row {
            id: workspaces
            spacing: 12

            property int total: 10
            property int current: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

            property int start: {
                if (current <= 3)
                    return 1;
                if (current >= total - 2)
                    return total - 4;
                return current - 2;
            }

            x: -(start - 1) * 32

            Behavior on x {
                NumberAnimation {
                    duration: 300
                    easing.type: Easing.OutCubic
                }
            }

            Repeater {
                model: workspaces.total

                Rectangle {
                    required property int index
                    property int wsNumber: index + 1
                    property bool active: wsNumber === workspaces.current

                    width: active ? 40 : 20
                    height: 20
                    radius: 10

                    color: active ? Globals.foreground : "transparent"

                    Behavior on width {
                        NumberAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: parent.wsNumber - 1
                        color: parent.active ? Globals.background : Globals.foreground
                        font.pixelSize: 18
                        font.family: Globals.fontFamily
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Hyprland.dispatch(`workspace ${parent.wsNumber.toString()}`)
                        cursorShape: Qt.PointingHandCursor
                    }
                }
            }
        }
    }
}
