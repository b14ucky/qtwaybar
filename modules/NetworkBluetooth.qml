pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Item {
    id: root

    property int targetHeight: 0
    property int rightOffset: 0

    property bool isNetworkExpanded: false
    property bool isBluetoothExpanded: false

    width: networkCapsule.width
    height: targetHeight

    function getWifiIcon(perc) {
        if (perc <= 0)
            return "󰤮";
        if (perc < 20)
            return "󰤯";
        if (perc < 40)
            return "󰤟";
        if (perc < 60)
            return "󰤢";
        if (perc < 80)
            return "󰤥";
        return "󰤨";
    }

    // --- NETWORK / BLUETOOTH (IN BAR) ---
    Rectangle {
        id: networkCapsule
        height: parent.height
        width: network.width + 10 + bluetooth.width + 5
        color: Globals.background
        radius: 17

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            rightPadding: 5

            // --- NETWORK ---
            Item {
                id: network
                width: 35
                height: root.targetHeight
                anchors.verticalCenter: parent.verticalCenter

                property string currentIcon: "󰤮"

                Timer {
                    id: netPoller
                    interval: 3000
                    running: true
                    repeat: true
                    triggeredOnStart: true
                    onTriggered: {
                        activeNetProc.running = false;
                        activeNetProc.running = true;
                    }
                }

                Process {
                    id: activeNetProc
                    command: ["sh", "-c", "nmcli -t -f TYPE,STATE device | grep -q 'ethernet:connected' && echo 'eth' || { WIFI=$(nmcli -t -f IN-USE,SIGNAL device wifi list | grep '^\\*' | cut -d: -f2); [ -n \"$WIFI\" ] && echo \"$WIFI\" || echo 'none'; }"]
                    running: false

                    stdout: SplitParser {
                        onRead: data => {
                            let res = data.trim();

                            if (!res || res === "none") {
                                network.currentIcon = "󰤮";
                                return;
                            }

                            if (res === "eth") {
                                network.currentIcon = "󰀂";
                            } else {
                                let signal = parseInt(res);
                                if (!isNaN(signal)) {
                                    network.currentIcon = root.getWifiIcon(signal);
                                } else {
                                    network.currentIcon = "󰤮";
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "white"
                    opacity: networkMouse.containsMouse ? 0.1 : 0.0
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }
                }

                Text {
                    text: network.currentIcon
                    anchors.centerIn: parent
                    font.family: Globals.iconFont
                    font.pixelSize: 18
                    color: Globals.foreground
                }

                MouseArea {
                    id: networkMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.isNetworkExpanded = !root.isNetworkExpanded;
                        root.isBluetoothExpanded = false;
                    }
                }
            }

            // --- BLUETOOTH ---
            Item {
                id: bluetooth
                width: 35
                height: root.targetHeight
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "white"
                    opacity: bluetoothMouse.containsMouse ? 0.1 : 0.0
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }
                }

                Text {
                    text: ""
                    anchors.centerIn: parent
                    font.family: Globals.iconFont
                    font.pixelSize: 18
                    color: Globals.foreground
                }

                MouseArea {
                    id: bluetoothMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: {
                        root.isBluetoothExpanded = !root.isBluetoothExpanded;
                        root.isNetworkExpanded = false;
                    }
                }
            }
        }
    }

    // ==========================================
    // WINDOW: NETWORK MENU (POPUP)
    // ==========================================
    // qmllint disable uncreatable-type
    PanelWindow {
        id: networkPopup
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
            windows: [networkPopup]
            active: root.isNetworkExpanded
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.isNetworkExpanded = false;
                wifiList.expandedSsid = "";
            }
            cursorShape: Qt.PointingHandCursor
        }

        Rectangle {
            id: netPopupBg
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
                    when: !root.isNetworkExpanded
                    PropertyChanges {
                        netPopupBg.width: 75
                        netPopupBg.height: root.targetHeight
                        netPopupBg.opacity: 0.0
                    }
                    PropertyChanges {
                        netContentColumn.opacity: 0.0
                    }
                },
                State {
                    name: "expanded"
                    when: root.isNetworkExpanded
                    PropertyChanges {
                        netPopupBg.width: 300
                        netPopupBg.height: 400
                        netPopupBg.opacity: 1.0
                    }
                    PropertyChanges {
                        netContentColumn.opacity: 1.0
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
                            target: networkPopup
                            property: "visible"
                            value: true
                        }
                        NumberAnimation {
                            target: netPopupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: netPopupBg
                            property: "width"
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: netPopupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.OutBack
                        }
                        NumberAnimation {
                            target: netContentColumn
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
                            target: netContentColumn
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: netPopupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: netPopupBg
                            property: "width"
                            duration: 150
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: netPopupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        PropertyAction {
                            target: networkPopup
                            property: "visible"
                            value: false
                        }
                    }
                }
            ]

            Column {
                id: netContentColumn
                anchors.fill: parent
                anchors.margins: 15
                spacing: 15

                // --- HEADER WITH REFRESH BUTTON ---
                Item {
                    width: parent.width
                    height: 30

                    Text {
                        text: "WiFi Networks"
                        color: Globals.foregroundAccent
                        font.bold: true
                        font.pixelSize: 18
                        font.family: Globals.fontFamily
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: refreshMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            text: "󰑐"
                            color: Globals.foregroundAccent
                            font.pixelSize: 18
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            id: refreshMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                wifiModel.clear();
                                wifiProc.running = false;
                                wifiProc.command = ["sh", "-c", "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list --rescan yes;echo"];
                                wifiProc.running = true;
                            }
                        }
                    }
                }

                // --- NETWORK LIST ---
                ListView {
                    id: wifiList
                    width: parent.width
                    height: 300
                    clip: true
                    spacing: 8

                    property string expandedSsid: ""

                    model: ListModel {
                        id: wifiModel
                        ListElement {
                            ssid: "Initializing..."
                            signal: 0
                            secured: false
                            connected: false
                        }
                    }

                    delegate: Rectangle {
                        id: delegateRoot
                        width: wifiList.width

                        required property string ssid
                        required property int signal
                        required property bool secured
                        required property bool connected
                        property bool isExpanded: wifiList.expandedSsid === ssid
                        height: isExpanded ? (connected ? 90 : (secured ? 130 : 90)) : 50

                        color: connected ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                        radius: 10
                        clip: true

                        border.width: connected ? 1 : 0
                        border.color: Globals.foregroundAccent

                        Behavior on height {
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }

                        // --- HEADER (FIXED 50px) ---
                        Item {
                            id: topPart
                            width: parent.width
                            height: 50

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: if (!delegateRoot.connected)
                                    delegateRoot.color = Qt.rgba(1, 1, 1, 0.08)
                                onExited: if (!delegateRoot.connected)
                                    delegateRoot.color = "transparent"
                                onClicked: {
                                    if (delegateRoot.isExpanded) {
                                        wifiList.expandedSsid = "";
                                    } else {
                                        wifiList.expandedSsid = delegateRoot.ssid;
                                    }
                                }
                            }

                            Item {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12

                                Text {
                                    id: wifiIconText
                                    text: root.getWifiIcon(delegateRoot.signal)
                                    color: delegateRoot.connected ? "#50fa7b" : Globals.foreground
                                    font.pixelSize: 18
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Text {
                                    id: lockIconText
                                    text: ""
                                    color: Globals.foreground
                                    opacity: 0.5
                                    font.pixelSize: 16
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: (delegateRoot.secured && !delegateRoot.connected)
                                }

                                Column {
                                    anchors.left: wifiIconText.right
                                    anchors.right: lockIconText.visible ? lockIconText.left : parent.right
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter

                                    Text {
                                        text: delegateRoot.ssid
                                        color: Globals.foreground
                                        font.pixelSize: 14
                                        font.bold: delegateRoot.connected
                                        font.family: Globals.fontFamily
                                        elide: Text.ElideRight
                                        width: parent.width
                                    }

                                    Text {
                                        text: "Connected"
                                        color: "#50fa7b"
                                        font.pixelSize: 10
                                        font.family: Globals.fontFamily
                                        visible: delegateRoot.connected
                                    }
                                }
                            }
                        }

                        // --- DROPDOWN CONTENT (PASSWORD AND BUTTONS) ---
                        Column {
                            anchors.top: topPart.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 10
                            anchors.topMargin: 0
                            spacing: 8
                            opacity: delegateRoot.isExpanded ? 1.0 : 0.0
                            visible: opacity > 0

                            // --- PASSWORD FIELD ---
                            Rectangle {
                                width: parent.width
                                height: 30
                                color: Qt.rgba(1, 1, 1, 0.05)
                                radius: 5
                                border.width: passInput.activeFocus ? 1 : 0
                                border.color: Globals.foregroundAccent
                                visible: delegateRoot.secured && !delegateRoot.connected

                                TextInput {
                                    id: passInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    color: Globals.foreground
                                    echoMode: TextInput.Password
                                    font.family: Globals.fontFamily
                                    font.pixelSize: 12
                                    verticalAlignment: TextInput.AlignVCenter
                                    clip: true
                                }
                            }

                            // --- BUTTONS ---
                            Row {
                                width: parent.width
                                height: 30
                                spacing: 10

                                // --- CONNECT / DISCONNECT ---
                                // --- CANCEL ---
                                Rectangle {
                                    width: (parent.width - 10) / 2
                                    height: parent.height
                                    color: delegateRoot.connected ? "#ff5555" : Globals.foregroundAccent
                                    radius: 5

                                    Text {
                                        text: delegateRoot.connected ? "Disconnect" : "Connect"
                                        color: Globals.background
                                        font.bold: true
                                        font.pixelSize: 12
                                        anchors.centerIn: parent
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (delegateRoot.connected) {
                                                root.disconnectFromWifi(delegateRoot.ssid);
                                            } else {
                                                root.connectToWifi(delegateRoot.ssid, passInput.text, delegateRoot.secured);
                                            }
                                        }
                                    }
                                }

                                Rectangle {
                                    width: (parent.width - 10) / 2
                                    height: parent.height
                                    color: Qt.rgba(1, 1, 1, 0.1)
                                    radius: 5

                                    Text {
                                        text: "Cancel"
                                        color: Globals.foreground
                                        font.pixelSize: 12
                                        anchors.centerIn: parent
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: wifiList.expandedSsid = ""
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ==========================================
    // WINDOW: BLUETOOTH MENU (POPUP)
    // ==========================================
    // qmllint disable uncreatable-type
    PanelWindow {
        id: bluetoothPopup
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
            windows: [bluetoothPopup]
            active: root.isBluetoothExpanded
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.isBluetoothExpanded = false;
                btList.expandedMac = "";
            }
            cursorShape: Qt.PointingHandCursor
        }

        Rectangle {
            id: btPopupBg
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
                    when: !root.isBluetoothExpanded
                    PropertyChanges {
                        btPopupBg.width: 75
                        btPopupBg.height: root.targetHeight
                        btPopupBg.opacity: 0.0
                    }
                    PropertyChanges {
                        btContentColumn.opacity: 0.0
                    }
                },
                State {
                    name: "expanded"
                    when: root.isBluetoothExpanded
                    PropertyChanges {
                        btPopupBg.width: 300
                        btPopupBg.height: 400
                        btPopupBg.opacity: 1.0
                    }
                    PropertyChanges {
                        btContentColumn.opacity: 1.0
                    }
                }
            ]

            transitions: [
                Transition {
                    from: "collapsed"
                    to: "expanded"
                    SequentialAnimation {
                        PropertyAction {
                            target: bluetoothPopup
                            property: "visible"
                            value: true
                        }
                        NumberAnimation {
                            target: btPopupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: btPopupBg
                            property: "width"
                            duration: 200
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: btPopupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.OutBack
                        }
                        NumberAnimation {
                            target: btContentColumn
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
                            target: btContentColumn
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: btPopupBg
                            property: "height"
                            duration: 300
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: btPopupBg
                            property: "width"
                            duration: 150
                            easing.type: Easing.InCubic
                        }
                        NumberAnimation {
                            target: btPopupBg
                            property: "opacity"
                            duration: 100
                            easing.type: Easing.InCubic
                        }
                        PropertyAction {
                            target: bluetoothPopup
                            property: "visible"
                            value: false
                        }
                    }
                }
            ]

            Column {
                id: btContentColumn
                anchors.fill: parent
                anchors.margins: 15
                spacing: 15

                // --- HEADER WITH SCAN BUTTON ---
                Item {
                    width: parent.width
                    height: 30

                    Text {
                        text: "Bluetooth Devices"
                        color: Globals.foregroundAccent
                        font.bold: true
                        font.pixelSize: 18
                        font.family: Globals.fontFamily
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: btRefreshMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            text: "󰑐"
                            color: Globals.foregroundAccent
                            font.pixelSize: 18
                            anchors.centerIn: parent
                        }

                        MouseArea {
                            id: btRefreshMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                btProc.running = false;
                                btProc.command = ["sh", "-c", "bluetoothctl --timeout 5 scan on > /dev/null; CONNECTED=$(bluetoothctl devices Connected | awk '{print $2}'); bluetoothctl devices | while read -r line; do MAC=$(echo \"$line\" | awk '{print $2}'); NAME=$(echo \"$line\" | cut -d' ' -f3-); if echo \"$CONNECTED\" | grep -q \"$MAC\"; then echo \"Device $MAC true $NAME\"; else echo \"Device $MAC false $NAME\"; fi; done"];
                                btProc.running = true;
                            }
                        }
                    }
                }

                // --- BLUETOOTH LIST ---
                ListView {
                    id: btList
                    width: parent.width
                    height: 300
                    clip: true
                    spacing: 8

                    property string expandedMac: ""

                    model: ListModel {
                        id: btModel
                        ListElement {
                            mac: "00:00:00:00:00:00"
                            name: "Initializing..."
                            connected: false
                        }
                    }

                    delegate: Rectangle {
                        id: btDelegateRoot
                        width: btList.width

                        required property string mac
                        required property string name
                        required property bool connected
                        property bool isExpanded: btList.expandedMac === mac
                        property bool isConnecting: false

                        height: isExpanded ? 90 : 50

                        color: connected ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                        radius: 10
                        clip: true

                        border.width: connected ? 1 : 0
                        border.color: Globals.foregroundAccent

                        Behavior on height {
                            NumberAnimation {
                                duration: 200
                                easing.type: Easing.OutCubic
                            }
                        }

                        Timer {
                            id: resetConnectingTimer
                            interval: 5000
                            onTriggered: btDelegateRoot.isConnecting = false
                        }

                        // --- HEADER (FIXED 50px) ---
                        Item {
                            id: btTopPart
                            width: parent.width
                            height: 50

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: if (!btDelegateRoot.connected)
                                    btDelegateRoot.color = Qt.rgba(1, 1, 1, 0.08)
                                onExited: if (!btDelegateRoot.connected)
                                    btDelegateRoot.color = "transparent"
                                onClicked: {
                                    if (btDelegateRoot.isExpanded) {
                                        btList.expandedMac = "";
                                    } else {
                                        btList.expandedMac = btDelegateRoot.mac;
                                    }
                                }
                            }

                            Item {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12

                                Text {
                                    id: btIconText
                                    text: btDelegateRoot.connected ? "󰂱" : "󰂯"
                                    color: btDelegateRoot.connected ? "#50fa7b" : Globals.foreground
                                    font.pixelSize: 18
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Column {
                                    anchors.left: btIconText.right
                                    anchors.right: parent.right
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter

                                    Text {
                                        text: btDelegateRoot.name
                                        color: Globals.foreground
                                        font.pixelSize: 14
                                        font.bold: btDelegateRoot.connected
                                        font.family: Globals.fontFamily
                                        elide: Text.ElideRight
                                        width: parent.width
                                    }

                                    Text {
                                        text: btDelegateRoot.isConnecting ? "Connecting..." : "Connected"
                                        color: btDelegateRoot.isConnecting ? "#f1fa8c" : "#50fa7b"
                                        font.pixelSize: 10
                                        font.family: Globals.fontFamily
                                        visible: btDelegateRoot.connected || btDelegateRoot.isConnecting
                                    }
                                }
                            }
                        }

                        // --- DROPDOWN CONTENT (BUTTONS) ---
                        Column {
                            anchors.top: btTopPart.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 10
                            anchors.topMargin: 0
                            spacing: 8
                            opacity: btDelegateRoot.isExpanded ? 1.0 : 0.0
                            visible: opacity > 0

                            // --- BUTTONS ---
                            Row {
                                width: parent.width
                                height: 30
                                spacing: 10

                                // --- CONNECT / DISCONNECT ---
                                // --- CANCEL ---
                                Rectangle {
                                    width: (parent.width - 10) / 2
                                    height: parent.height
                                    color: btDelegateRoot.connected ? "#ff5555" : (btDelegateRoot.isConnecting ? "#44475a" : Globals.foregroundAccent)
                                    radius: 5

                                    Text {
                                        text: btDelegateRoot.connected ? "Disconnect" : (btDelegateRoot.isConnecting ? "Connecting..." : "Connect")
                                        color: (btDelegateRoot.isConnecting && !btDelegateRoot.connected) ? "#f8f8f2" : Globals.background
                                        font.bold: true
                                        font.pixelSize: 12
                                        anchors.centerIn: parent
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: btDelegateRoot.isConnecting ? Qt.ArrowCursor : Qt.PointingHandCursor
                                        onClicked: {
                                            if (btDelegateRoot.isConnecting)
                                                return;

                                            if (btDelegateRoot.connected) {
                                                root.disconnectFromBt(btDelegateRoot.mac);
                                            } else {
                                                btDelegateRoot.isConnecting = true;
                                                resetConnectingTimer.start();
                                                root.connectToBt(btDelegateRoot.mac);
                                            }
                                        }
                                    }
                                }

                                Rectangle {
                                    width: (parent.width - 10) / 2
                                    height: parent.height
                                    color: Qt.rgba(1, 1, 1, 0.1)
                                    radius: 5

                                    Text {
                                        text: "Cancel"
                                        color: Globals.foreground
                                        font.pixelSize: 12
                                        anchors.centerIn: parent
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: btList.expandedMac = ""
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =============================
    // PROCESSES, CONNECTIONS AND FUNCTIONS FOR NETWORK WIDGET
    // =============================

    Process {
        id: wifiProc
        command: ["sh", "-c", "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list --rescan no;echo"]
        running: false

        stdout: SplitParser {
            onRead: data => {
                let line = data.trim();
                if (!line)
                    return;

                let parts = line.split(':');
                if (parts.length >= 4) {
                    let isConnected = parts[0] === "*";
                    let ssid = parts[1];
                    let signal = parseInt(parts[2]) || 0;
                    let secured = parts[3] !== "";

                    if (ssid === "")
                        return;

                    let networkData = {
                        "connected": isConnected,
                        "ssid": ssid,
                        "signal": signal,
                        "secured": secured
                    };

                    if (isConnected) {
                        wifiModel.insert(0, networkData);
                    } else {
                        wifiModel.append(networkData);
                    }
                }
            }
        }
    }

    Process {
        id: connectProc
        running: false

        stdout: SplitParser {
            onRead: data => {
                if (data.toLowerCase().includes("successfully activated")) {
                    wifiList.expandedSsid = "";
                    wifiModel.clear();
                    wifiProc.running = true;
                }
            }
        }
    }

    function connectToWifi(ssid, password, isSecured) {
        let cmd = [];
        if (isSecured) {
            cmd = ["nmcli", "device", "wifi", "connect", ssid, "password", password];
        } else {
            cmd = ["nmcli", "device", "wifi", "connect", ssid];
        }

        connectProc.command = cmd;
        connectProc.running = true;
    }

    Process {
        id: disconnectProc
        running: false

        stdout: SplitParser {
            onRead: data => {
                wifiList.expandedSsid = "";
                wifiModel.clear();
                wifiProc.running = true;
            }
        }
    }

    function disconnectFromWifi(ssid) {
        disconnectProc.command = ["nmcli", "connection", "down", "id", ssid];
        disconnectProc.running = true;
    }

    Connections {
        target: root
        function onIsNetworkExpandedChanged() {
            if (root.isNetworkExpanded) {
                capsuleCollapseTimer.stop();
                networkCapsule.width = 300;

                wifiModel.clear();
                wifiProc.running = false;
                wifiProc.command = ["sh", "-c", "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list --rescan no;echo"];
                wifiProc.running = true;
            } else {
                capsuleCollapseTimer.start();
            }
        }
    }

    // =============================
    // PROCESSES, CONNECTIONS AND FUNCTIONS FOR BLUETOOTH WIDGET
    // =============================

    Process {
        id: btProc
        command: ["sh", "-c", "CONNECTED=$(bluetoothctl devices Connected | awk '{print $2}'); bluetoothctl devices | while read -r line; do MAC=$(echo \"$line\" | awk '{print $2}'); NAME=$(echo \"$line\" | cut -d' ' -f3-); if echo \"$CONNECTED\" | grep -q \"$MAC\"; then echo \"Device $MAC true $NAME\"; else echo \"Device $MAC false $NAME\"; fi; done"]
        running: false

        stdout: SplitParser {
            onRead: data => {
                let line = data.trim();
                if (!line)
                    return;

                let parts = line.split(' ');
                if (parts.length >= 4 && parts[0] === "Device") {
                    let mac = parts[1];
                    let isConnected = parts[2] === "true";
                    let name = parts.slice(3).join(' ');

                    let found = false;
                    for (let i = 0; i < btModel.count; i++) {
                        if (btModel.get(i).mac === mac) {
                            btModel.setProperty(i, "connected", isConnected);
                            btModel.setProperty(i, "name", name);
                            found = true;
                            break;
                        }
                    }

                    if (!found) {
                        btModel.append({
                            "mac": mac,
                            "name": name,
                            "connected": isConnected
                        });
                    }
                }
            }
        }
    }

    Process {
        id: btActionProc
        running: false

        stdout: SplitParser {
            onRead: data => {
                btList.expandedMac = "";
                btProc.running = false;
                btProc.running = true;
            }
        }
    }

    function connectToBt(mac) {
        btActionProc.command = ["bluetoothctl", "connect", mac];
        btActionProc.running = true;
    }

    function disconnectFromBt(mac) {
        btActionProc.command = ["bluetoothctl", "disconnect", mac];
        btActionProc.running = true;
    }

    Connections {
        target: root
        function onIsBluetoothExpandedChanged() {
            if (root.isBluetoothExpanded) {
                capsuleCollapseTimer.stop();
                networkCapsule.width = 300;

                btModel.clear();
                btProc.running = false;
                btProc.running = true;
            } else {
                capsuleCollapseTimer.start();
            }
        }
    }

    // ANIMATION TIMER

    Timer {
        id: capsuleCollapseTimer
        interval: 550
        repeat: false
        onTriggered: {
            networkCapsule.width = network.width + 10 + bluetooth.width + 5;
        }
    }
}
