pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Item {
    id: clockModule

    property int targetHeight: 0
    property int rightOffset: 0
    property var calendarDate: new Date()
    property bool isExpanded: false

    width: clockCapsule.width
    height: targetHeight

    // --- CLOCK / DATE ---
    Rectangle {
        id: clockCapsule
        height: parent.height
        width: date.width + clock.width + 30
        color: Globals.background
        radius: 17

        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                let now = new Date();
                dateText.text = Qt.formatDateTime(now, "MM/dd dddd");
                clockText.text = " " + Qt.formatDateTime(now, "HH:mm");
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 10

            // --- DATE ---
            Item {
                id: date
                width: dateText.implicitWidth
                height: parent.parent.height

                Text {
                    id: dateText
                    anchors.centerIn: parent
                    font.family: Globals.fontFamily
                    font.pixelSize: 16
                    color: Globals.foreground
                }
            }

            // --- CLOCK ---
            Item {
                id: clock
                width: clockText.implicitWidth
                height: parent.parent.height

                Text {
                    id: clockText
                    anchors.centerIn: parent
                    font.family: Globals.fontFamily
                    font.pixelSize: 16
                    color: Globals.foreground
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: clockModule.isExpanded = !clockModule.isExpanded
        }
    }

    // ==========================================
    // WINDOW: CALENDAR (POPUP)
    // ==========================================
    // qmllint disable uncreatable-type
    PanelWindow {
        id: calendarPopup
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
            windows: [calendarPopup]
            active: clockModule.isExpanded
        }

        MouseArea {
            anchors.fill: parent
            onClicked: clockModule.isExpanded = false
            cursorShape: Qt.PointingHandCursor
        }

        Rectangle {
            id: calBg
            color: Globals.background
            radius: 17

            anchors {
                top: parent.top
                topMargin: 7
                right: parent.right
                rightMargin: clockModule.rightOffset
            }

            MouseArea {
                anchors.fill: parent
                onClicked: clockModule.isExpanded = false
                cursorShape: Qt.PointingHandCursor
                property var lastScrollTime: 0

                onWheel: wheel => {
                    let currentTime = Date.now();
                    if (currentTime - lastScrollTime > 200) {
                        let d = new Date(clockModule.calendarDate);

                        if (wheel.angleDelta.y > 0) {
                            d.setMonth(d.getMonth() - 1);
                        } else if (wheel.angleDelta.y < 0) {
                            d.setMonth(d.getMonth() + 1);
                        }

                        clockModule.calendarDate = d;
                        lastScrollTime = currentTime;
                    }
                }
            }

            states: [
                State {
                    name: "collapsed"
                    when: !clockModule.isExpanded
                    PropertyChanges {
                        calBg.width: clockCapsule.width
                        calBg.height: clockModule.height
                        calBg.opacity: 0
                    }
                    PropertyChanges {
                        calContent.opacity: 0
                    }
                },
                State {
                    name: "expanded"
                    when: clockModule.isExpanded
                    PropertyChanges {
                        calBg.width: 320
                        calBg.height: 360
                        calBg.opacity: 1
                    }
                    PropertyChanges {
                        calContent.opacity: 1
                    }
                }
            ]

            transitions: [
                Transition {
                    from: "collapsed"
                    to: "expanded"
                    SequentialAnimation {
                        PropertyAction {
                            target: calendarPopup
                            property: "visible"
                            value: true
                        }
                        NumberAnimation {
                            target: calBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: calBg
                            property: "width"
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: calBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.OutBack
                        }
                        NumberAnimation {
                            target: calContent
                            property: "opacity"
                            duration: 150
                            easing.type: Easing.Linear
                        }
                    }
                },
                Transition {
                    from: "expanded"
                    to: "collapsed"
                    SequentialAnimation {
                        NumberAnimation {
                            target: calContent
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: calBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: calBg
                            property: "width"
                            duration: 150
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: calBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        PropertyAction {
                            target: calendarPopup
                            property: "visible"
                            value: false
                        }
                    }
                }
            ]

            Column {
                id: calContent
                anchors.fill: parent
                anchors.margins: 15
                spacing: 12

                // --- HEADER WITH ARROWS ---
                Item {
                    width: parent.width
                    height: 40

                    // BUTTON UP (previous month)
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 8
                        color: Qt.rgba(1, 1, 1, 0.05)
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.centerIn: parent
                            text: "↑"
                            font.pixelSize: 16
                            font.bold: true
                            color: Globals.hyprteal
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                let d = new Date(clockModule.calendarDate);
                                d.setMonth(d.getMonth() - 1);
                                clockModule.calendarDate = d;
                            }
                        }
                    }

                    // MONTH TEXT (centered)
                    Text {
                        text: Qt.formatDate(clockModule.calendarDate, "MMMM yyyy")
                        font.pixelSize: 20
                        font.bold: true
                        font.family: Globals.fontFamily
                        color: Globals.hyprteal
                        anchors.centerIn: parent
                    }

                    // BUTTON DOWN (next month)
                    Rectangle {
                        width: 32
                        height: 32
                        radius: 8
                        color: Qt.rgba(1, 1, 1, 0.05)
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            anchors.centerIn: parent
                            text: "↓"
                            font.pixelSize: 16
                            font.bold: true
                            color: Globals.hyprteal
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                let d = new Date(clockModule.calendarDate);
                                d.setMonth(d.getMonth() + 1);
                                clockModule.calendarDate = d;
                            }
                        }
                    }
                }

                // --- DAYS NAMES (Mon, Tue,...) ---
                Grid {
                    columns: 7
                    spacing: 10
                    anchors.horizontalCenter: parent.horizontalCenter
                    Repeater {
                        model: ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
                        Text {
                            required property string modelData
                            width: 30
                            text: modelData
                            font.pixelSize: 11
                            font.bold: true
                            font.family: Globals.fontFamily
                            color: Globals.foregroundAccent
                            opacity: 0.6
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }

                // --- DAYS GRID ---
                Grid {
                    id: calendarGrid
                    columns: 7
                    spacing: 10
                    anchors.horizontalCenter: parent.horizontalCenter

                    readonly property int firstDayOffset: {
                        let d = new Date(clockModule.calendarDate.getFullYear(), clockModule.calendarDate.getMonth(), 1);
                        let day = d.getDay();
                        return day === 0 ? 6 : day - 1;
                    }
                    property int daysInMonth: new Date(clockModule.calendarDate.getFullYear(), clockModule.calendarDate.getMonth() + 1, 0).getDate()

                    Repeater {
                        model: calendarGrid.firstDayOffset
                        Item {
                            width: 30
                            height: 30
                        }
                    }

                    Repeater {
                        model: calendarGrid.daysInMonth

                        Rectangle {
                            width: 30
                            height: 30
                            radius: 8

                            required property int index
                            property int day: index + 1
                            property bool isToday: {
                                let now = new Date();
                                return day === now.getDate() && clockModule.calendarDate.getMonth() === now.getMonth() && clockModule.calendarDate.getFullYear() === now.getFullYear();
                            }

                            color: isToday ? Globals.foregroundAccent : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: parent.day
                                color: parent.isToday ? Globals.background : Globals.foreground
                                font.pixelSize: 13
                                font.bold: parent.isToday
                                font.family: Globals.fontFamily
                            }
                        }
                    }
                }
            }
        }
    }
}
