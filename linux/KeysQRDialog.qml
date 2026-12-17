import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

Window {
    id: root
    title: qsTr("Magic Cloud Keys")
    flags: Qt.Dialog
    modality: Qt.WindowModal
    color: Theme.bg

    width: Math.min(Screen.width * 0.8, 340)
    height: Math.min(Screen.height * 0.8, 430)

    property string irk: ""
    property string encKey: ""

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        Text {
            Layout.fillWidth: true
            text: qsTr("Magic Cloud Keys")
            horizontalAlignment: Text.AlignHCenter
            color: Theme.text
            font.pixelSize: 18
            font.weight: Font.Bold
        }

        // QR codes need a light background to be scannable, whatever the theme
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 160
            radius: Theme.radius
            color: "white"
            border.width: 1
            border.color: Theme.border

            Image {
                id: qrCodeImage
                anchors.centerIn: parent
                width: Math.min(parent.width, parent.height) - 32
                height: width
                fillMode: Image.PreserveAspectFit
                smooth: false
                source: "image://qrcode/" + root.encKey + ";" + root.irk

                BusyIndicator {
                    anchors.centerIn: parent
                    running: qrCodeImage.status === Image.Loading
                }

                Text {
                    anchors.centerIn: parent
                    visible: qrCodeImage.status === Image.Error
                    text: qsTr("Failed to generate QR code")
                    color: "#6B7280"
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: qsTr("Scan this QR code to transfer the Magic Cloud Keys to another device")
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: Theme.subtext
            font.pixelSize: 13
        }

        PillButton {
            Layout.alignment: Qt.AlignHCenter
            text: qsTr("Close")
            onClicked: root.close()
        }
    }
}
