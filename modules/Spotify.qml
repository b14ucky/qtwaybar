pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Item {
    id: root

    property int targetHeight: 0

    property bool isIslandExpanded: false
    property var currentPlayer: null

    width: 250
    height: targetHeight

    property string songText: {
        if (root.currentPlayer && root.currentPlayer.metadata) {
            var artist = root.currentPlayer.metadata["xesam:artist"] || "";
            var title = root.currentPlayer.metadata["xesam:title"] || "";
            if (Array.isArray(artist))
                artist = artist.join(", ");
            var full = artist ? (title + " - " + artist) : title;
            return full || "Track unavailable";
        }
        return "Spotify is off";
    }

    // --- BAR CAPSULE ---
    Rectangle {
        id: capsule
        anchors.fill: parent
        radius: 17
        color: Globals.background

        Text {
            id: musicIcon
            text: ""
            color: Globals.foreground
            font.pixelSize: 16
            font.family: Globals.fontFamily || "sans-serif"
            anchors.left: parent.left
            anchors.leftMargin: 15
            anchors.verticalCenter: parent.verticalCenter
            z: 2
        }

        Item {
            id: clipContainer
            anchors.left: musicIcon.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 10
            anchors.rightMargin: 15
            clip: true

            Text {
                id: marqueeText
                text: root.songText
                color: Globals.foreground
                font.pixelSize: 16
                font.family: Globals.fontFamily || "sans-serif"
                anchors.verticalCenter: parent.verticalCenter

                anchors.left: marqueeText.implicitWidth <= clipContainer.width ? clipContainer.left : undefined

                x: 0
                SequentialAnimation on x {
                    running: marqueeText.implicitWidth > clipContainer.width
                    loops: Animation.Infinite

                    PauseAnimation {
                        duration: 1500
                    }
                    NumberAnimation {
                        to: -(marqueeText.implicitWidth - clipContainer.width)
                        duration: marqueeText.implicitWidth * 15
                        easing.type: Easing.InOutSine
                    }
                    PauseAnimation {
                        duration: 1500
                    }
                    NumberAnimation {
                        to: 0
                        duration: 800
                        easing.type: Easing.InOutQuad
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.isIslandExpanded = !root.isIslandExpanded
        }
    }

    // ==========================================
    // WINDOW: ISLAND MENU (POPUP)
    // ==========================================
    // qmllint disable uncreatable-type
    PanelWindow {
        id: islandPopup

        visible: false

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            onClicked: root.isIslandExpanded = false
            cursorShape: Qt.PointingHandCursor
        }

        Rectangle {
            id: popupBg
            color: Globals.background
            radius: 17

            anchors {
                top: parent.top
                topMargin: 7
                horizontalCenter: parent.horizontalCenter
            }

            MouseArea {
                // If one day something breaks and somehow clicking the buttons inside
                // the popup is going to make the popup close, uncomment the lines below
                // NOTE: clicks inside the popup will no longer close the popup
                //       clicking outside will be needed for the window to close
                // anchors.fill: parent
            }

            states: [
                State {
                    name: "collapsed"
                    when: !root.isIslandExpanded
                    PropertyChanges {
                        popupBg.width: 250
                        popupBg.height: root.targetHeight
                        popupBg.opacity: 0.0
                    }
                    PropertyChanges {
                        contentColumn.opacity: 0.0
                    }
                },
                State {
                    name: "expanded"
                    when: root.isIslandExpanded
                    PropertyChanges {
                        popupBg.width: 300
                        popupBg.height: 450
                        popupBg.opacity: 1.0
                    }
                    PropertyChanges {
                        contentColumn.opacity: 1.0
                    }
                }
            ]

            transitions: [
                // Opening Animation
                Transition {
                    from: "collapsed"
                    to: "expanded"
                    SequentialAnimation {
                        // INSTANT: Make window visible
                        PropertyAction {
                            target: islandPopup
                            property: "visible"
                            value: true
                        }

                        // 1. Make rectangle appear
                        NumberAnimation {
                            target: popupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                        // 2. Stretch to the sides (250 -> 300)
                        NumberAnimation {
                            target: popupBg
                            property: "width"
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                        // 3. Stretch downwards (root.targetHeight -> 450)
                        NumberAnimation {
                            target: popupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.OutBack
                        }
                        // 4. Texts and buttons appear
                        NumberAnimation {
                            target: contentColumn
                            property: "opacity"
                            duration: 150
                            easing.type: Easing.Linear
                        }
                    }
                },
                // Closing animation
                Transition {
                    from: "expanded"
                    to: "collapsed"
                    SequentialAnimation {
                        // 1. Hide texts and buttons
                        NumberAnimation {
                            target: contentColumn
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        // 2. Fold to the top (450 -> root.targetHeight)
                        NumberAnimation {
                            target: popupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.InCubic
                        }
                        // 3. Fold to the middle (300 -> 250)
                        NumberAnimation {
                            target: popupBg
                            property: "width"
                            duration: 150
                            easing.type: Easing.InCubic
                        }
                        // 4. Make transparent
                        NumberAnimation {
                            target: popupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }

                        // IN THE END: Hide whole window to unlock the mouse
                        PropertyAction {
                            target: islandPopup
                            property: "visible"
                            value: false
                        }
                    }
                }
            ]

            Column {
                id: contentColumn
                anchors.centerIn: parent
                spacing: 20
                width: parent.width

                // --- ALBUM COVER (tis not workin: Rectangle acting as a mask) ---
                Rectangle {
                    id: albumArtWrapper
                    width: 260
                    height: 260
                    color: "#1a1a1a"
                    radius: 17
                    clip: true
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: albumArt.source !== ""

                    Image {
                        id: albumArt
                        anchors.fill: parent
                        source: root.currentPlayer && root.currentPlayer.metadata ? (root.currentPlayer.metadata["mpris:artUrl"] || "") : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                // --- TITLE AND ARTIST ---
                Column {
                    width: parent.width
                    spacing: 5

                    // --- TITLE ---
                    Item {
                        id: titleContainer
                        width: parent.width - 40
                        height: titleText.implicitHeight
                        anchors.horizontalCenter: parent.horizontalCenter
                        clip: true

                        Text {
                            id: titleText
                            text: root.currentPlayer && root.currentPlayer.metadata ? (root.currentPlayer.metadata["xesam:title"] || "Unavailable") : "Unavailable"
                            color: Globals.foregroundAccent
                            font.pixelSize: 18
                            font.bold: true

                            anchors.horizontalCenter: implicitWidth <= parent.width ? parent.horizontalCenter : undefined

                            SequentialAnimation on x {
                                running: titleText.implicitWidth > titleContainer.width && root.isIslandExpanded
                                loops: Animation.Infinite
                                PauseAnimation {
                                    duration: 2000
                                }
                                NumberAnimation {
                                    to: -(titleText.implicitWidth - titleContainer.width)
                                    duration: Math.max(1000, titleText.implicitWidth * 20)
                                    easing.type: Easing.InOutSine
                                }
                                PauseAnimation {
                                    duration: 2000
                                }
                                NumberAnimation {
                                    to: 0
                                    duration: 1000
                                    easing.type: Easing.InOutQuad
                                }
                            }
                        }
                    }

                    // --- ARTIST ---
                    Item {
                        id: artistContainer
                        width: parent.width - 60
                        height: artistText.implicitHeight
                        anchors.horizontalCenter: parent.horizontalCenter
                        clip: true

                        Text {
                            id: artistText
                            text: (root.currentPlayer && root.currentPlayer.metadata && root.currentPlayer.metadata["xesam:artist"]) ? [].concat(root.currentPlayer.metadata["xesam:artist"]).join(", ") : ""
                            color: Globals.foreground
                            font.pixelSize: 13

                            anchors.horizontalCenter: implicitWidth <= parent.width ? parent.horizontalCenter : undefined

                            SequentialAnimation on x {
                                running: artistText.implicitWidth > artistContainer.width && root.isIslandExpanded
                                loops: Animation.Infinite
                                PauseAnimation {
                                    duration: 2500
                                }
                                NumberAnimation {
                                    to: -(artistText.implicitWidth - artistContainer.width)
                                    duration: Math.max(1000, artistText.implicitWidth * 25)
                                    easing.type: Easing.InOutSine
                                }
                                PauseAnimation {
                                    duration: 2000
                                }
                                NumberAnimation {
                                    to: 0
                                    duration: 1000
                                    easing.type: Easing.InOutQuad
                                }
                            }
                        }
                    }
                }

                // --- STEERING BUTTONS ---
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10
                    height: 60

                    // --- PREVIOUS BUTTON ---
                    Item {
                        width: 50
                        height: 50

                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            id: prevBg
                            anchors.fill: parent
                            radius: width / 2
                            color: "white"
                            opacity: prevMouse.containsMouse ? 0.1 : 0.0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "󰒮"
                            color: root.currentPlayer && root.currentPlayer.canGoPrevious ? Globals.foregroundAccent : "#444"
                            font.pixelSize: 32
                            font.family: Globals.iconFont
                        }

                        MouseArea {
                            id: prevMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (root.currentPlayer)
                                root.currentPlayer.previous()
                        }
                    }

                    // --- PLAY/PAUSE BUTTON ---
                    Item {
                        width: 60
                        height: 60

                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            id: playBg
                            anchors.fill: parent
                            radius: width / 2
                            color: "white"
                            opacity: playMouse.containsMouse ? 0.15 : 0.0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: root.currentPlayer && root.currentPlayer.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"
                            color: Globals.foregroundAccent
                            font.pixelSize: 45
                            font.family: Globals.iconFont
                        }

                        MouseArea {
                            id: playMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.currentPlayer) {
                                    if (root.currentPlayer.playbackState === MprisPlaybackState.Playing)
                                        root.currentPlayer.pause();
                                    else
                                        root.currentPlayer.play();
                                }
                            }
                        }
                    }

                    // --- NEXT BUTTON ---
                    Item {
                        width: 50
                        height: 50

                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            id: nextBg
                            anchors.fill: parent
                            radius: width / 2
                            color: "white"
                            opacity: nextMouse.containsMouse ? 0.1 : 0.0
                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "󰒭"
                            color: root.currentPlayer && root.currentPlayer.canGoNext ? Globals.foregroundAccent : "#444"
                            font.pixelSize: 32
                            font.family: Globals.iconFont
                        }

                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (root.currentPlayer)
                                root.currentPlayer.next()
                        }
                    }
                }
            }
        }
    }
}
