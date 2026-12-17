import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: mainWindow
    visible: !airPodsTrayApp.hideOnStart
    width: 440
    height: 720
    minimumWidth: 380
    minimumHeight: 520
    title: "LibrePods"
    objectName: "mainWindowObject"
    color: Theme.bg

    Behavior on color { ColorAnimation { duration: 200 } }

    onClosing: mainWindow.visible = false

    function reopen(pageToLoad) {
        if (pageToLoad == "settings") {
            if (stackView.depth == 1)
                stackView.push(settingsPage)
        } else {
            if (stackView.depth > 1)
                stackView.pop()
        }

        if (!mainWindow.visible)
            mainWindow.visible = true
        raise()
        requestActivate()
    }

    readonly property var device: airPodsTrayApp.deviceInfo
    readonly property var battery: airPodsTrayApp.deviceInfo.battery
    readonly property bool connected: airPodsTrayApp.airpodsConnected
    readonly property bool anyBattery: battery.leftPodAvailable || battery.rightPodAvailable
                                       || battery.caseAvailable || battery.headsetAvailable

    // Mouse back/forward buttons
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.BackButton | Qt.ForwardButton
        onClicked: (mouse) => {
            if (mouse.button === Qt.BackButton && stackView.depth > 1)
                stackView.pop()
        }
    }

    Shortcut {
        sequence: "Esc"
        onActivated: if (stackView.depth > 1) stackView.pop()
    }

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: mainPage

        pushEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "x"; from: stackView.width * 0.2; to: 0; duration: 240; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            }
        }
        pushExit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 }
        }
        popEnter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
        }
        popExit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "x"; from: 0; to: stackView.width * 0.2; duration: 220; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 180 }
            }
        }
    }

    // ---------------------------------------------------------------- Main page
    Component {
        id: mainPage

        Item {
            Flickable {
                id: flick
                anchors.fill: parent
                contentWidth: width
                contentHeight: content.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                ColumnLayout {
                    id: content
                    x: 20
                    y: 20
                    width: flick.width - 40
                    spacing: 12

                    // Header
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                Layout.fillWidth: true
                                text: mainWindow.device.deviceName !== "" ? mainWindow.device.deviceName : "AirPods"
                                color: Theme.text
                                font.pixelSize: 26
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                implicitWidth: statusRow.implicitWidth + 20
                                implicitHeight: 24
                                radius: 12
                                color: mainWindow.connected ? Qt.rgba(0.19, 0.82, 0.35, 0.15) : Theme.surface2

                                Row {
                                    id: statusRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Rectangle {
                                        width: 8
                                        height: 8
                                        radius: 4
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: mainWindow.connected ? Theme.green : Theme.subtext

                                        SequentialAnimation on opacity {
                                            running: !mainWindow.connected
                                            loops: Animation.Infinite
                                            NumberAnimation { to: 0.3; duration: 900 }
                                            NumberAnimation { to: 1; duration: 900 }
                                        }
                                    }
                                    Text {
                                        text: mainWindow.connected ? qsTr("Connected") : qsTr("Disconnected")
                                        color: mainWindow.connected ? Theme.green : Theme.subtext
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                    }
                                }
                            }
                        }

                        IconButton {
                            Layout.alignment: Qt.AlignTop
                            glyph: "\uf958"
                            onClicked: stackView.push(settingsPage)
                        }
                    }

                    // Battery card
                    Card {
                        Layout.topMargin: 8
                        padding: 20

                        RowLayout {
                            visible: mainWindow.anyBattery
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 16

                            PodColumn {
                                visible: mainWindow.battery.leftPodAvailable
                                inEar: mainWindow.device.leftPodInEar
                                iconSource: "qrc:/icons/assets/" + mainWindow.device.podIcon
                                batteryLevel: mainWindow.battery.leftPodLevel
                                isCharging: mainWindow.battery.leftPodCharging
                                indicator: "L"
                                label: qsTr("Left")
                            }
                            PodColumn {
                                visible: mainWindow.battery.rightPodAvailable
                                inEar: mainWindow.device.rightPodInEar
                                iconSource: "qrc:/icons/assets/" + mainWindow.device.podIcon
                                batteryLevel: mainWindow.battery.rightPodLevel
                                isCharging: mainWindow.battery.rightPodCharging
                                indicator: "R"
                                label: qsTr("Right")
                            }
                            PodColumn {
                                visible: mainWindow.battery.caseAvailable
                                iconSource: "qrc:/icons/assets/" + mainWindow.device.caseIcon
                                batteryLevel: mainWindow.battery.caseLevel
                                isCharging: mainWindow.battery.caseCharging
                                label: qsTr("Case")
                            }
                            PodColumn {
                                visible: mainWindow.battery.headsetAvailable
                                ringSize: 120
                                iconSource: "qrc:/icons/assets/" + mainWindow.device.podIcon
                                batteryLevel: mainWindow.battery.headsetLevel
                                isCharging: mainWindow.battery.headsetCharging
                                label: qsTr("Headphones")
                            }
                        }

                        // Empty state
                        ColumnLayout {
                            visible: !mainWindow.anyBattery
                            Layout.fillWidth: true
                            spacing: 10

                            Image {
                                Layout.alignment: Qt.AlignHCenter
                                Layout.preferredWidth: 150
                                Layout.preferredHeight: 110
                                source: "qrc:/icons/assets/airpods.png"
                                fillMode: Image.PreserveAspectFit
                                mipmap: true
                                opacity: 0.55
                            }
                            Text {
                                Layout.fillWidth: true
                                text: qsTr("No AirPods detected")
                                horizontalAlignment: Text.AlignHCenter
                                color: Theme.text
                                font.pixelSize: 16
                                font.weight: Font.DemiBold
                            }
                            Text {
                                Layout.fillWidth: true
                                text: qsTr("Open the case near your computer, or connect your AirPods in the Bluetooth settings.")
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                                color: Theme.subtext
                                font.pixelSize: 13
                            }
                        }
                    }

                    // Noise control
                    SectionLabel {
                        visible: mainWindow.connected
                        text: qsTr("Noise Control")
                    }
                    Card {
                        visible: mainWindow.connected
                        padding: 10

                        NoiseModeSelector {
                            labels: [qsTr("Off"), qsTr("Noise Cancellation"), qsTr("Transparency"), qsTr("Adaptive")]
                            currentIndex: mainWindow.device.noiseControlMode
                            onActivated: (i) => airPodsTrayApp.setNoiseControlModeInt(i)
                        }

                        ColumnLayout {
                            visible: mainWindow.device.adaptiveModeActive
                            Layout.fillWidth: true
                            Layout.topMargin: 14
                            Layout.leftMargin: 6
                            Layout.rightMargin: 6
                            Layout.bottomMargin: 4
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    Layout.fillWidth: true
                                    text: qsTr("Adaptive Noise Level")
                                    color: Theme.text
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                }
                                Text {
                                    text: Math.round(adaptiveSlider.value)
                                    color: Theme.accent
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                }
                            }

                            Slider {
                                id: adaptiveSlider
                                Layout.fillWidth: true
                                from: 0
                                to: 100
                                stepSize: 1
                                value: mainWindow.device.adaptiveNoiseLevel

                                Timer {
                                    id: debounceTimer
                                    interval: 500
                                    onTriggered: if (!adaptiveSlider.pressed) airPodsTrayApp.setAdaptiveNoiseLevel(Math.round(adaptiveSlider.value))
                                }
                                onPressedChanged: if (!pressed) airPodsTrayApp.setAdaptiveNoiseLevel(Math.round(value))
                                onValueChanged: if (pressed) debounceTimer.restart()

                                background: Rectangle {
                                    x: adaptiveSlider.leftPadding
                                    y: adaptiveSlider.topPadding + adaptiveSlider.availableHeight / 2 - height / 2
                                    width: adaptiveSlider.availableWidth
                                    height: 6
                                    radius: 3
                                    color: Theme.track

                                    Rectangle {
                                        width: adaptiveSlider.visualPosition * parent.width
                                        height: parent.height
                                        radius: 3
                                        color: Theme.accent
                                    }
                                }
                                handle: Rectangle {
                                    x: adaptiveSlider.leftPadding + adaptiveSlider.visualPosition * (adaptiveSlider.availableWidth - width)
                                    y: adaptiveSlider.topPadding + adaptiveSlider.availableHeight / 2 - height / 2
                                    width: 22
                                    height: 22
                                    radius: 11
                                    color: "white"
                                    border.width: 1
                                    border.color: Qt.rgba(0, 0, 0, 0.12)
                                    scale: adaptiveSlider.pressed ? 1.12 : 1
                                    Behavior on scale { NumberAnimation { duration: 100 } }
                                }
                            }
                        }
                    }

                    // Features
                    SectionLabel {
                        visible: mainWindow.connected
                        text: qsTr("Features")
                    }
                    Card {
                        visible: mainWindow.connected
                        padding: 4

                        ToggleRow {
                            title: qsTr("Conversational Awareness")
                            subtitle: qsTr("Lowers media volume and boosts voices when you start speaking")
                            value: mainWindow.device.conversationalAwareness
                            onToggled: (c) => airPodsTrayApp.setConversationalAwareness(c)
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Hearing Aid")
                            subtitle: qsTr("Use the hearing assistance features of your AirPods")
                            value: mainWindow.device.hearingAidEnabled
                            onToggled: (c) => airPodsTrayApp.setHearingAidEnabled(c)
                        }
                    }
                }
            }
        }
    }

    // ------------------------------------------------------------ Settings page
    Component {
        id: settingsPage

        Item {
            Flickable {
                id: sflick
                anchors.fill: parent
                contentWidth: width
                contentHeight: scontent.implicitHeight + 40
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                ColumnLayout {
                    id: scontent
                    x: 20
                    y: 20
                    width: sflick.width - 40
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 4
                        spacing: 12

                        IconButton {
                            glyph: "\uecb1"
                            onClicked: stackView.pop()
                        }
                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Settings")
                            color: Theme.text
                            font.pixelSize: 24
                            font.weight: Font.Bold
                        }
                    }

                    // Appearance
                    SectionLabel { text: qsTr("Appearance") }
                    Card {
                        padding: 14
                        spacing: 10

                        Text {
                            text: qsTr("Theme")
                            color: Theme.text
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            model: [qsTr("System"), qsTr("Light"), qsTr("Dark")]
                            currentIndex: Theme.mode
                            onActivated: (i) => Theme.setMode(i)
                        }
                    }

                    // Ear detection
                    SectionLabel { text: qsTr("Ear Detection") }
                    Card {
                        padding: 14
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("Pause media when removing AirPods")
                            color: Theme.text
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            wrapMode: Text.WordWrap
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            model: [qsTr("One Removed"), qsTr("Both Removed"), qsTr("Never")]
                            currentIndex: airPodsTrayApp.earDetectionBehavior
                            onActivated: (i) => airPodsTrayApp.earDetectionBehavior = i
                        }
                    }

                    // General
                    SectionLabel { text: qsTr("General") }
                    Card {
                        padding: 4

                        ToggleRow {
                            title: qsTr("Auto-Start on Login")
                            subtitle: qsTr("Starts LibrePods hidden in the system tray")
                            value: airPodsTrayApp.autoStartManager.autoStartEnabled
                            onToggled: (c) => airPodsTrayApp.autoStartManager.autoStartEnabled = c
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Enable System Notifications")
                            value: airPodsTrayApp.notificationsEnabled
                            onToggled: (c) => airPodsTrayApp.notificationsEnabled = c
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Low Battery Alerts")
                            subtitle: qsTr("Notify at 20% and 10%")
                            value: airPodsTrayApp.lowBatteryAlerts
                            onToggled: (c) => airPodsTrayApp.lowBatteryAlerts = c
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Cross-Device Connectivity with Android")
                            subtitle: qsTr("Hand off your AirPods between this computer and your phone")
                            value: airPodsTrayApp.crossDeviceEnabled
                            onToggled: (c) => airPodsTrayApp.setCrossDeviceEnabled(c)
                        }
                    }

                    // AirPods
                    SectionLabel {
                        visible: mainWindow.connected
                        text: qsTr("AirPods")
                    }
                    Card {
                        visible: mainWindow.connected
                        padding: 4

                        ToggleRow {
                            title: qsTr("One Bud ANC Mode")
                            subtitle: qsTr("Enable ANC when using one AirPod (more noise reduction, but uses more battery)")
                            value: mainWindow.device.oneBudANCMode
                            onToggled: (c) => airPodsTrayApp.setOneBudANCMode(c)
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Off Mode in Press and Hold")
                            subtitle: qsTr("Include the Off mode when switching modes by pressing the stem")
                            value: mainWindow.device.allowOffOption
                            onToggled: (c) => airPodsTrayApp.setAllowOffOption(c)
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Volume Swipe")
                            subtitle: qsTr("Swipe up or down on the stem to change the volume (AirPods Pro 2)")
                            value: mainWindow.device.volumeSwipe
                            onToggled: (c) => airPodsTrayApp.setVolumeSwipe(c)
                        }
                        Divider {}
                        ToggleRow {
                            title: qsTr("Personalized Volume")
                            subtitle: qsTr("Adjusts media volume to your environment")
                            value: mainWindow.device.adaptiveVolume
                            onToggled: (c) => airPodsTrayApp.setAdaptiveVolume(c)
                        }
                        Divider {}
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.margins: 12
                            spacing: 8

                            Text {
                                text: qsTr("Name")
                                color: Theme.text
                                font.pixelSize: 14
                                font.weight: Font.Medium
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                InputField {
                                    id: newNameField
                                    Layout.fillWidth: true
                                    placeholderText: mainWindow.device.deviceName
                                    maximumLength: 32
                                    onAccepted: renameBtn.clicked()
                                }
                                PillButton {
                                    id: renameBtn
                                    text: qsTr("Rename")
                                    enabled: newNameField.text.length > 0
                                    onClicked: {
                                        if (newNameField.text.length === 0) return
                                        airPodsTrayApp.renameAirPods(newNameField.text)
                                        newNameField.text = ""
                                    }
                                }
                            }
                        }
                    }

                    // Connection
                    SectionLabel { text: qsTr("Connection") }
                    Card {
                        padding: 4

                        SettingRow {
                            title: qsTr("Bluetooth Retry Attempts")
                            subtitle: qsTr("Number of attempts to reconnect")
                            Stepper {
                                from: 1
                                to: 10
                                value: airPodsTrayApp.retryAttempts
                                onValueModified: (v) => airPodsTrayApp.retryAttempts = v
                            }
                        }
                        Divider {}
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.margins: 12
                            spacing: 8

                            Text {
                                text: qsTr("Phone Bluetooth MAC address")
                                color: Theme.text
                                font.pixelSize: 14
                                font.weight: Font.Medium
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                InputField {
                                    id: newPhoneMacField
                                    Layout.fillWidth: true
                                    placeholderText: (PHONE_MAC_ADDRESS !== "" ? PHONE_MAC_ADDRESS : "00:00:00:00:00:00")
                                    maximumLength: 32
                                    font.family: "monospace"
                                    onAccepted: macBtn.clicked()
                                }
                                PillButton {
                                    id: macBtn
                                    text: qsTr("Apply")
                                    enabled: newPhoneMacField.text.length > 0
                                    onClicked: {
                                        if (newPhoneMacField.text.length === 0) return
                                        airPodsTrayApp.setPhoneMac(newPhoneMacField.text)
                                        newPhoneMacField.text = ""
                                    }
                                }
                            }
                            Text {
                                Layout.fillWidth: true
                                visible: airPodsTrayApp.phoneMacStatus !== ""
                                text: airPodsTrayApp.phoneMacStatus
                                color: Theme.subtext
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    // Keyboard shortcuts
                    SectionLabel { text: qsTr("Keyboard Shortcuts") }
                    Card {
                        padding: 4

                        ShortcutRow {
                            title: qsTr("Switch Noise Cancellation / Transparency")
                            command: "noise:toggle"
                        }
                        Divider {}
                        ShortcutRow {
                            title: qsTr("Cycle through all modes")
                            command: "noise:next"
                        }
                        Divider {}
                        ShortcutRow {
                            title: qsTr("Toggle Conversational Awareness")
                            command: "ca:toggle"
                        }
                        Divider {}
                        ShortcutRow {
                            title: qsTr("Battery status in a terminal")
                            command: "status"
                        }
                        Text {
                            Layout.fillWidth: true
                            Layout.margins: 12
                            text: qsTr("Add these commands as custom shortcuts in your desktop keyboard settings.")
                            color: Theme.subtext
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }

                    // Advanced
                    SectionLabel { text: qsTr("Advanced") }
                    Card {
                        padding: 4

                        SettingRow {
                            title: qsTr("Magic Cloud Keys")
                            subtitle: qsTr("Transfer the keys to another device with a QR code")
                            PillButton {
                                primary: false
                                text: qsTr("Show QR")
                                onClicked: keysQrDialog.show()
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        horizontalAlignment: Text.AlignHCenter
                        text: "LibrePods"
                        color: Theme.subtext
                        font.pixelSize: 11
                        opacity: 0.7
                    }

                    KeysQRDialog {
                        id: keysQrDialog
                        encKey: mainWindow.device.magicAccEncKey
                        irk: mainWindow.device.magicAccIRK
                    }
                }
            }
        }
    }
}
