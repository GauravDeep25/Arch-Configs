import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

PanelWindow {
    id: notifPanel
    visible: true
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; right: true }
    margins { top: 40; bottom: 10; right: root.notifVisible ? 6 : -450 }
    implicitWidth: 380
    color: "transparent"
    focusable: true
    WlrLayershell.keyboardFocus: root.notifVisible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    Behavior on margins.right { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

    Item {
        anchors.fill: parent
        focus: root.notifVisible

        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                root.notifVisible = false
                event.accepted = true
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.7)
            radius: 4

            HoverHandler {
                onHoveredChanged: root.setPanelHover("notif", hovered)
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: root.notifDnd ? "󰂛" : "󰂚"
                        color: root.notifDnd ? root.walColor1 : root.walColor5
                        font.pixelSize: 20
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Text {
                        text: "Notifications"
                        color: root.walColor5
                        font.pixelSize: 16
                        font.bold: true
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        width: dndRow.implicitWidth + 14
                        height: 26
                        radius: 2
                        color: root.notifDnd ? Qt.rgba(root.walColor1.r, root.walColor1.g, root.walColor1.b, 0.22) : Qt.rgba(0, 0, 0, 0.3)
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Row {
                            id: dndRow
                            anchors.centerIn: parent
                            spacing: 5
                            Text {
                                text: root.notifDnd ? "󰂛" : "󰂚"
                                color: root.notifDnd ? root.walColor1 : root.walColor8
                                font.pixelSize: 11
                                font.family: "JetBrainsMono Nerd Font"
                            }
                            Text {
                                text: "DND"
                                color: root.notifDnd ? root.walColor1 : root.walColor8
                                font.pixelSize: 10
                                font.bold: true
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.notifDnd = !root.notifDnd
                        }
                    }

                    Rectangle {
                        width: 64
                        height: 26
                        radius: 2
                        visible: root.notifCount > 0
                        color: clearAllMa.containsMouse ? Qt.rgba(root.walColor1.r, root.walColor1.g, root.walColor1.b, 0.22) : Qt.rgba(0, 0, 0, 0.3)
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: "Clear"
                            color: clearAllMa.containsMouse ? root.walColor1 : root.walForeground
                            font.pixelSize: 10
                            font.bold: true
                            font.family: "JetBrainsMono Nerd Font"
                        }

                        MouseArea {
                            id: clearAllMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.clearAllNotifications()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: Qt.rgba(0, 0, 0, 0.3)
                    radius: 3
                    clip: true

                    ListView {
                        id: notifListView
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 8
                        boundsBehavior: Flickable.StopAtBounds
                        model: root.notifModel

                        delegate: Rectangle {
                            id: notifCard
                            required property var modelData
                            width: notifListView.width
                            height: cardCol.implicitHeight + 20
                            radius: 3
                            color: Qt.rgba(0, 0, 0, 0.35)
                            border.width: modelData && modelData.urgency === NotificationUrgency.Critical ? 1 : 0
                            border.color: root.walColor1

                            ColumnLayout {
                                id: cardCol
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 5

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Text {
                                        text: (modelData && modelData.appName) ? modelData.appName : "Notification"
                                        color: (modelData && modelData.urgency === NotificationUrgency.Critical) ? root.walColor1 : root.walColor5
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.family: "JetBrainsMono Nerd Font"
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Rectangle {
                                        width: 20
                                        height: 20
                                        radius: 6
                                        color: dismissMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰅖"
                                            color: root.walColor8
                                            font.pixelSize: 10
                                            font.family: "JetBrainsMono Nerd Font"
                                        }

                                        MouseArea {
                                            id: dismissMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (modelData) modelData.dismiss()
                                            }
                                        }
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: (modelData && modelData.summary) ? modelData.summary : ""
                                    color: root.walForeground
                                    font.pixelSize: 12
                                    font.bold: true
                                    font.family: "JetBrainsMono Nerd Font"
                                    wrapMode: Text.Wrap
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible: text !== ""
                                    text: (modelData && modelData.body) ? modelData.body : ""
                                    color: root.walColor8
                                    font.pixelSize: 11
                                    font.family: "JetBrainsMono Nerd Font"
                                    wrapMode: Text.Wrap
                                    maximumLineCount: 5
                                    elide: Text.ElideRight
                                }

                                Row {
                                    spacing: 6
                                    visible: modelData && modelData.actions && modelData.actions.length > 0

                                    Repeater {
                                        model: modelData ? modelData.actions : []
                                        delegate: Rectangle {
                                            required property var modelData
                                            width: actionLbl.implicitWidth + 14
                                            height: 22
                                            radius: 6
                                            color: actionMa.containsMouse ? Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.3) : Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.15)
                                            Text {
                                                id: actionLbl
                                                anchors.centerIn: parent
                                                text: modelData.text || "Open"
                                                color: root.walColor5
                                                font.pixelSize: 10
                                                font.family: "JetBrainsMono Nerd Font"
                                            }
                                            MouseArea {
                                                id: actionMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: modelData.invoke()
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        ScrollBar.vertical: ScrollBar { active: true; width: 4 }
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 8
                        visible: root.notifCount === 0

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.notifDnd ? "󰂛" : "󰂚"
                            color: root.walColor8
                            font.pixelSize: 28
                            font.family: "JetBrainsMono Nerd Font"
                            opacity: 0.6
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.notifDnd ? "Do Not Disturb is on" : "No notifications"
                            color: root.walColor8
                            font.pixelSize: 12
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: root
        function onNotifVisibleChanged() {
            if (root.notifVisible) {
                focusTimer.start()
            } else {
                root.setPanelHover("notif", false)
            }
        }
    }

    Timer {
        id: focusTimer
        interval: 50
        repeat: false
        onTriggered: {
            notifPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.Exclusive
            releaseTimer.start()
        }
    }

    Timer {
        id: releaseTimer
        interval: 100
        repeat: false
        onTriggered: {
            notifPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.OnDemand
        }
    }
}
