import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: calendarPanel
    visible: true
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true }
    margins { top: root.calendarVisible ? 42 : -360 }
    implicitWidth: 330
    implicitHeight: 315
    color: "transparent"
    focusable: true
    WlrLayershell.keyboardFocus: root.calendarVisible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    Behavior on margins.top { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

    property int displayMonth: new Date().getMonth()
    property int displayYear: new Date().getFullYear()
    property var dayNames: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    function prevMonth() {
        if (displayMonth === 0) {
            displayMonth = 11
            displayYear -= 1
        } else {
            displayMonth -= 1
        }
    }

    function nextMonth() {
        if (displayMonth === 11) {
            displayMonth = 0
            displayYear += 1
        } else {
            displayMonth += 1
        }
    }

    function resetToday() {
        var now = new Date()
        displayMonth = now.getMonth()
        displayYear = now.getFullYear()
    }

    property var daysModel: {
        var first = new Date(displayYear, displayMonth, 1)
        var offset = (first.getDay() + 6) % 7
        var daysInMonth = new Date(displayYear, displayMonth + 1, 0).getDate()
        var daysInPrev = new Date(displayYear, displayMonth, 0).getDate()
        var today = new Date()
        var list = []

        for (var i = offset - 1; i >= 0; i--) {
            list.push({ day: daysInPrev - i, current: false, isToday: false })
        }
        for (var d = 1; d <= daysInMonth; d++) {
            var isT = (d === today.getDate() && displayMonth === today.getMonth() && displayYear === today.getFullYear())
            list.push({ day: d, current: true, isToday: isT })
        }
        while (list.length < 42) {
            list.push({ day: list.length - (offset + daysInMonth) + 1, current: false, isToday: false })
        }
        return list
    }

    Item {
        anchors.fill: parent
        focus: root.calendarVisible

        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                root.calendarVisible = false
                event.accepted = true
            } else if (event.key === Qt.Key_Left) {
                calendarPanel.prevMonth()
                event.accepted = true
            } else if (event.key === Qt.Key_Right) {
                calendarPanel.nextMonth()
                event.accepted = true
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.72)
            radius: 4

            HoverHandler {
                onHoveredChanged: root.setPanelHover("calendar", hovered)
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 2
                        color: prevMa.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.3)
                        Text {
                            anchors.centerIn: parent
                            text: "󰅁"
                            color: root.walColor5
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        MouseArea {
                            id: prevMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: calendarPanel.prevMonth()
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.formatDate(new Date(calendarPanel.displayYear, calendarPanel.displayMonth, 1), "MMMM yyyy")
                        color: root.walColor5
                        font.pixelSize: 14
                        font.bold: true
                        font.family: "JetBrainsMono Nerd Font"

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: calendarPanel.resetToday()
                        }
                    }

                    Rectangle {
                        width: 28
                        height: 28
                        radius: 2
                        color: nextMa.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.3)
                        Text {
                            anchors.centerIn: parent
                            text: "󰅂"
                            color: root.walColor5
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        MouseArea {
                            id: nextMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: calendarPanel.nextMonth()
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 7
                    rowSpacing: 4
                    columnSpacing: 4

                    Repeater {
                        model: calendarPanel.dayNames
                        delegate: Text {
                            required property string modelData
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            color: root.walColor8
                            font.pixelSize: 10
                            font.bold: true
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }

                    Repeater {
                        model: calendarPanel.daysModel
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 2
                            color: modelData.isToday ? root.walColor5 : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: modelData.day.toString()
                                color: modelData.isToday ? root.walBackground : (modelData.current ? root.walForeground : Qt.rgba(root.walColor8.r, root.walColor8.g, root.walColor8.b, 0.45))
                                font.pixelSize: 11
                                font.bold: modelData.isToday
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: root
        function onCalendarVisibleChanged() {
            if (root.calendarVisible) {
                calendarPanel.resetToday()
                focusTimer.start()
            } else {
                root.setPanelHover("calendar", false)
            }
        }
    }

    Timer {
        id: focusTimer
        interval: 50
        repeat: false
        onTriggered: {
            calendarPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.Exclusive
            releaseTimer.start()
        }
    }

    Timer {
        id: releaseTimer
        interval: 100
        repeat: false
        onTriggered: {
            calendarPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.OnDemand
        }
    }
}
