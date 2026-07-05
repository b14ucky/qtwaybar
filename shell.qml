pragma ComponentBehavior: Unbound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "./modules"

ShellRoot {
    id: root

    property var currentPlayer: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null

    // ==========================================
    // WINDOW 1: BAR
    // ==========================================
    PanelWindow {
        id: mainBar
        anchors {
            top: true
            left: true
            right: true
        }
        margins {
            left: 10
            right: 10
            bottom: -5
        }
        implicitHeight: 50
        color: "transparent"

        // --- LEFT ---
        Row {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            // --- WORKSPACES ---
            Workspaces {
                id: workspacesContainer
            }

            // --- UPDATES ---
            Updates {
                id: updatesWidget
                targetHeight: workspacesContainer.height
            }
        }

        // --- SPOTIFY ---
        Spotify {
            id: mediaIsland
            currentPlayer: root.currentPlayer
            targetHeight: workspacesContainer.height
            anchors.centerIn: parent
            width: 250
        }

        // --- RIGHT ---
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            // --- CLOCK / DATE ---
            Clock {
                targetHeight: workspacesContainer.height
                rightOffset: hypridle.width + battery.width + cpu.width + networkBluetooth.width + volumeRoot.width + 60
            }

            // --- VOLUME ---
            Volume {
                id: volumeRoot
                targetHeight: workspacesContainer.height
                rightOffset: 10 + 5 + networkBluetooth.width + 10 + hypridle.width + 5 + battery.width + 5 + cpu.width + 5 + 10
            }

            // --- NETWORK / BLUETOOTH ---
            NetworkBluetooth {
                id: networkBluetooth
                targetHeight: workspacesContainer.height
                rightOffset: 10 + 5 + hypridle.width + 5 + battery.width + 5 + cpu.width + 5 + 10
            }

            // --- CPU / BATTER / HYPRIDLE ---
            Rectangle {

                height: workspacesContainer.height
                width: hypridle.width + 10 + battery.width + 10 + cpu.width
                color: Globals.background

                radius: 17

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5
                    rightPadding: 5

                    // --- CPU ---
                    Cpu {
                        id: cpu
                        targetHeight: workspacesContainer.height
                    }

                    // --- BATTERY ---
                    Battery {
                        id: battery
                        targetHeight: workspacesContainer.height
                    }

                    // --- HYPRIDLE ---
                    Hypridle {
                        id: hypridle
                        targetHeight: workspacesContainer.height
                    }
                }
            }
        }
    }
}
