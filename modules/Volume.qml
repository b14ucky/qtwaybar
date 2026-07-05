pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Item {
    id: root

    property int targetHeight: 0
    property int rightOffset: 0

    property bool isVolumeExpanded: false

    width: volumeCapsule.width
    height: targetHeight

    property int volLevel: 0
    property bool volMuted: false

    function updateStatus() {
        statusFetcher.running = false;
        statusFetcher.running = true;
    }

    function setAudioProfile(index) {
        setProfileProc.command = ["pw_profile", "auto", "set", index.toString()];
        setProfileProc.running = true;
    }

    Process {
        id: statusFetcher
        command: ["sh", "-c", "echo $(pamixer --get-volume) $(pamixer --get-mute)"]
        stdout: SplitParser {
            onRead: data => {
                let parts = data.trim().split(" ");
                if (parts.length >= 2) {
                    root.volLevel = parseInt(parts[0]);
                    root.volMuted = (parts[1] === "true");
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
                    root.updateStatus();
                }
            }
        }
    }

    Component.onCompleted: root.updateStatus()

    Process {
        id: toggleMute
        command: ["swayosd-client", "--output-volume", "mute-toggle"]
    }

    Process {
        id: setVolumeProc
        running: false
    }

    // --- VOLUME (IN BAR) ---
    Rectangle {
        id: volumeCapsule
        height: parent.height
        radius: 17
        color: Globals.background

        // --- CAPSULE STATES ---
        states: [
            State {
                name: "collapsed"
                when: !root.isVolumeExpanded
                PropertyChanges {
                    volumeCapsule.width: volumeRow.implicitWidth + 10
                }
            },
            State {
                name: "expanded"
                when: root.isVolumeExpanded
                PropertyChanges {
                    volumeCapsule.width: 300
                }
            }
        ]

        // --- TRANSITIONS ---
        transitions: [
            Transition {
                from: "collapsed"
                to: "expanded"
                NumberAnimation {
                    properties: "width"
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            },
            Transition {
                from: "expanded"
                to: "collapsed"
                SequentialAnimation {
                    PauseAnimation {
                        duration: 550
                    }
                    NumberAnimation {
                        properties: "width"
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }
            }
        ]

        Row {
            id: volumeRow
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 10
            spacing: 10

            Text {
                text: {
                    if (root.volMuted)
                        return "";
                    if (root.volLevel <= 0)
                        return "";
                    if (root.volLevel < 50)
                        return "";
                    return "";
                }
                font.family: Globals.iconFont
                font.pixelSize: 18
                color: root.volMuted ? "#ff5555" : Globals.foreground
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
                text: root.volLevel + "%"
                font.family: Globals.fontFamily
                font.pixelSize: 14
                color: root.volMuted ? "#666666" : Globals.foreground
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.isVolumeExpanded = !root.isVolumeExpanded;
                    }
                }
            }
        }
    }

    // ==========================================
    // WINDOW: VOLUME MENU (POPUP)
    // ==========================================
    // qmllint disable uncreatable-type
    PanelWindow {
        id: volumePopup
        visible: false

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        HyprlandFocusGrab {
            windows: [volumePopup]
            active: root.isVolumeExpanded
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.isVolumeExpanded = false;
            }
            cursorShape: Qt.PointingHandCursor
        }

        Rectangle {
            id: volPopupBg
            color: Globals.background
            radius: 17

            anchors {
                top: parent.top
                topMargin: 7
                right: parent.right
                rightMargin: root.rightOffset
            }

            states: [
                State {
                    name: "collapsed"
                    when: !root.isVolumeExpanded
                    PropertyChanges {
                        volPopupBg.width: 75
                        volPopupBg.height: root.targetHeight
                        volPopupBg.opacity: 0.0
                    }
                    PropertyChanges {
                        volContentColumn.opacity: 0.0
                    }
                },
                State {
                    name: "expanded"
                    when: root.isVolumeExpanded
                    PropertyChanges {
                        volPopupBg.width: 300
                        volPopupBg.height: 300
                        volPopupBg.opacity: 1.0
                    }
                    PropertyChanges {
                        volContentColumn.opacity: 1.0
                    }
                }
            ]

            transitions: [
                // Opening animation
                Transition {
                    from: "collapsed"
                    to: "expanded"
                    SequentialAnimation {
                        PropertyAction {
                            target: volumePopup
                            property: "visible"
                            value: true
                        }
                        NumberAnimation {
                            target: volPopupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: volPopupBg
                            property: "width"
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: volPopupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.OutBack
                        }
                        NumberAnimation {
                            target: volContentColumn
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
                        NumberAnimation {
                            target: volContentColumn
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: volPopupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: volPopupBg
                            property: "width"
                            duration: 150
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: volPopupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        PropertyAction {
                            target: volumePopup
                            property: "visible"
                            value: false
                        }
                    }
                }
            ]

            Column {
                id: volContentColumn
                anchors.fill: parent
                anchors.margins: 15
                spacing: 15

                // --- HEADER ---
                Item {
                    width: parent.width
                    height: 30

                    Text {
                        text: "Audio Settings"
                        color: Globals.foregroundAccent
                        font.bold: true
                        font.pixelSize: 18
                        font.family: Globals.fontFamily
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // --- VOLUME SLIDER SECTION ---
                Column {
                    width: parent.width
                    spacing: 12

                    // ICON AND PERCENT
                    Row {
                        spacing: 10
                        anchors.left: parent.left

                        Text {
                            text: {
                                if (root.volMuted)
                                    return "";
                                if (root.volLevel <= 0)
                                    return "";
                                if (root.volLevel < 50)
                                    return "";
                                return "";
                            }
                            font.family: Globals.iconFont
                            font.pixelSize: 18
                            color: root.volMuted ? "#ff5555" : Globals.foreground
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
                            text: (root.volMuted ? 0 : root.volLevel) + "%"
                            font.family: Globals.fontFamily
                            font.pixelSize: 14
                            color: root.volMuted ? "#666666" : Globals.foreground
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // SLIDER
                    Item {
                        id: sliderItem
                        width: parent.width
                        height: 24

                        property int visualVol: volMouseArea.pressed ? volMouseArea.dragVol : (root.volMuted ? 0 : root.volLevel)

                        Rectangle {
                            anchors.fill: parent
                            radius: height / 2
                            color: Qt.rgba(1, 1, 1, 0.05)

                            Rectangle {
                                height: parent.height
                                width: (sliderItem.visualVol / 100) * parent.width
                                radius: parent.height / 2
                                color: sliderItem.visualVol === 0 ? "#666666" : Globals.foregroundAccent

                                Behavior on width {
                                    enabled: !volMouseArea.pressed
                                    NumberAnimation {
                                        duration: 150
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            MouseArea {
                                id: volMouseArea
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor

                                property int dragVol: 0
                                property int lastSentVol: -1

                                function updateVolume(mouseX) {
                                    let percentage = Math.round((mouseX / width) * 100);
                                    if (percentage < 0)
                                        percentage = 0;
                                    if (percentage > 100)
                                        percentage = 100;

                                    dragVol = percentage;

                                    if (dragVol !== lastSentVol) {
                                        lastSentVol = dragVol;
                                        setVolumeProc.running = false;
                                        setVolumeProc.command = ["sh", "-c", "pamixer -u; pamixer --set-volume " + dragVol];
                                        setVolumeProc.running = true;
                                    }
                                }

                                onPressed: mouse => updateVolume(mouse.x)
                                onPositionChanged: mouse => {
                                    if (pressed)
                                        updateVolume(mouse.x);
                                }
                                onReleased: {
                                    lastSentVol = -1;
                                }
                            }
                        }
                    }
                }

                // --- AUDIO PROFILES LIST ---
                Text {
                    text: "Output Profiles"
                    color: Globals.foregroundAccent
                    font.bold: true
                    font.pixelSize: 14
                    font.family: Globals.fontFamily
                    anchors.left: parent.left
                }

                ListView {
                    id: profilesList
                    width: parent.width
                    height: 105
                    clip: true
                    spacing: 5
                    model: profileModel

                    delegate: Rectangle {
                        id: profileDelegate
                        width: profilesList.width
                        height: 35
                        color: profileMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                        radius: 8

                        required property string desc
                        required property int profIndex

                        Behavior on color {
                            ColorAnimation {
                                duration: 150
                            }
                        }

                        Text {
                            text: profileDelegate.desc
                            color: Globals.foreground
                            font.pixelSize: 12
                            font.family: Globals.fontFamily
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: profileMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.setAudioProfile(profileDelegate.profIndex);
                            }
                        }
                    }
                }
            }
        }
    }
    // =============================
    // PROCESSES FOR AUDIO PROFILES
    // =============================

    ListModel {
        id: profileModel
    }

    Process {
        id: fetchProfilesProc
        command: ["sh", "-c", "pw_profile auto --json"]
        running: false
        stdout: SplitParser {
            onRead: data => {
                try {
                    let parsed = JSON.parse(data);
                    profileModel.clear();

                    if (parsed && parsed.profiles) {
                        for (let i = 0; i < parsed.profiles.length; i++) {
                            let prof = parsed.profiles[i];
                            if (prof.available) {
                                profileModel.append({
                                    "profIndex": prof.index,
                                    "desc": prof.description
                                });
                            }
                        }
                    }
                } catch (e) {
                    console.error("Failed to parse pw_profile output:", e);
                }
            }
        }
    }

    Process {
        id: setProfileProc
        running: false
    }

    onIsVolumeExpandedChanged: {
        if (isVolumeExpanded) {
            fetchProfilesProc.running = false;
            fetchProfilesProc.running = true;
        }
    }
}
