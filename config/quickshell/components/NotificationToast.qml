import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: toastWin
    visible: !root.notifDnd && !root.notifVisible && root.toastQueue.length > 0
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    anchors { top: true; right: true }
    margins { top: 40; right: 10 }
    implicitWidth: 340
    implicitHeight: toastCol.implicitHeight + 4
    color: "transparent"

    Column {
        id: toastCol
        width: parent.width
        spacing: 8

        Repeater {
            model: root.toastQueue

            delegate: Rectangle {
                id: toastItem
                required property var modelData
                width: toastCol.width
                height: toastInner.implicitHeight + 20
                radius: 4
                color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.78)
                border.width: modelData.urgency === NotificationUrgency.Critical ? 1.5 : 1
                border.color: modelData.urgency === NotificationUrgency.Critical ? root.walColor1 : Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.35)

                Timer {
                    interval: modelData.urgency === NotificationUrgency.Critical ? 8000 : 5000
                    running: !toastMa.containsMouse
                    repeat: false
                    onTriggered: root.removeToast(modelData.id)
                }

                ColumnLayout {
                    id: toastInner
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            text: modelData.appName || "Notification"
                            color: modelData.urgency === NotificationUrgency.Critical ? root.walColor1 : root.walColor5
                            font.pixelSize: 10
                            font.bold: true
                            font.family: "JetBrainsMono Nerd Font"
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "󰅖"
                            color: root.walColor8
                            font.pixelSize: 10
                            font.family: "JetBrainsMono Nerd Font"
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -4
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.removeToast(modelData.id)
                                    if (modelData.notif) modelData.notif.dismiss()
                                }
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: modelData.summary || ""
                        color: root.walForeground
                        font.pixelSize: 12
                        font.bold: true
                        font.family: "JetBrainsMono Nerd Font"
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: text !== ""
                        text: modelData.body || ""
                        color: root.walColor8
                        font.pixelSize: 11
                        font.family: "JetBrainsMono Nerd Font"
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: toastMa
                    anchors.fill: parent
                    hoverEnabled: true
                    z: -1
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.removeToast(modelData.id)
                }
            }
        }
    }
}
