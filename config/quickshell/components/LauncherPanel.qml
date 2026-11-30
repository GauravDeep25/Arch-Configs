import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

PanelWindow {
    id: launcherPanel
    visible: true
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true }
    margins { top: 40; bottom: 10; left: root.launcherVisible ? 6 : -450 }
    implicitWidth: 420
    color: "transparent"
    focusable: true
    WlrLayershell.keyboardFocus: root.launcherVisible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    Behavior on margins.left { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.72)
        radius: 0
        border.width: 1
        border.color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.25)

        HoverHandler {
            onHoveredChanged: root.setPanelHover("launcher", hovered)
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                color: Qt.rgba(0, 0, 0, 0.35)
                radius: 0
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 0
                        color: root.activeTab === 0 ? Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.24) : "transparent"
                        border.width: root.activeTab === 0 ? 1 : 0
                        border.color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.5)
                        Behavior on color { ColorAnimation { duration: 150 } }
                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                text: "󰀻"
                                color: root.activeTab === 0 ? root.walColor5 : root.walColor8
                                font.pixelSize: 14
                                font.family: "JetBrainsMono Nerd Font"
                            }
                            Text {
                                text: "Apps"
                                color: root.activeTab === 0 ? root.walColor5 : root.walColor8
                                font.pixelSize: 13
                                font.bold: root.activeTab === 0
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.activeTab = 0
                                searchInput.forceActiveFocus()
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 0
                        color: root.activeTab === 1 ? Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.24) : "transparent"
                        border.width: root.activeTab === 1 ? 1 : 0
                        border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.5)
                        Behavior on color { ColorAnimation { duration: 150 } }
                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                text: "󰸉"
                                color: root.activeTab === 1 ? root.walColor13 : root.walColor8
                                font.pixelSize: 14
                                font.family: "JetBrainsMono Nerd Font"
                            }
                            Text {
                                text: "Walls"
                                color: root.activeTab === 1 ? root.walColor13 : root.walColor8
                                font.pixelSize: 13
                                font.bold: root.activeTab === 1
                                font.family: "JetBrainsMono Nerd Font"
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.activeTab = 1
                                if (!root.wallsLoaded) root.loadWallpapers()
                                wallSearchInput.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10
                    visible: root.activeTab === 0
                    opacity: root.activeTab === 0 ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: Qt.rgba(0, 0, 0, 0.35)
                        radius: 0
                        border.width: searchInput.activeFocus ? 1 : 0
                        border.color: root.walColor5
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8
                            Text {
                                text: "󰍉"
                                color: root.walColor8
                                font.pixelSize: 14
                                font.family: "JetBrainsMono Nerd Font"
                            }
                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: root.walForeground
                                font.pixelSize: 13
                                font.family: "JetBrainsMono Nerd Font"
                                verticalAlignment: TextInput.AlignVCenter
                                selectByMouse: true
                                clip: true
                                Text {
                                    text: "Search apps or run command..."
                                    color: root.walColor8
                                    visible: !parent.text
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    font: parent.font
                                    opacity: 0.65
                                }
                                onTextChanged: {
                                    root.searchTerm = text.toLowerCase()
                                    root.selectedIndex = 0
                                    appListView.contentY = 0
                                    root.touchPanelActivity()
                                }
                                Keys.onPressed: function(event) {
                                    if (event.key === Qt.Key_Down) {
                                        root.selectedIndex = Math.min(root.selectedIndex + 1, root.filteredApps.length - 1)
                                        appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Up) {
                                        root.selectedIndex = Math.max(root.selectedIndex - 1, 0)
                                        appListView.positionViewAtIndex(root.selectedIndex, ListView.Contain)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        if ((event.modifiers & Qt.ControlModifier) && searchInput.text.trim() !== "") {
                                            root.runCustomCommand(searchInput.text)
                                        } else if (root.filteredApps.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.filteredApps.length) {
                                            root.launchApp(root.filteredApps[root.selectedIndex])
                                        } else if (searchInput.text.trim() !== "") {
                                            root.runCustomCommand(searchInput.text)
                                        }
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Escape) {
                                        root.launcherVisible = false
                                        searchInput.text = ""
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Tab) {
                                        root.activeTab = 1
                                        if (!root.wallsLoaded) root.loadWallpapers()
                                        wallSearchInput.forceActiveFocus()
                                        event.accepted = true
                                    }
                                }
                            }
                            Text {
                                visible: searchInput.text.length > 0
                                text: "󰅖"
                                color: root.walColor8
                                font.pixelSize: 12
                                font.family: "JetBrainsMono Nerd Font"
                                opacity: clearAppMouse.containsMouse ? 1.0 : 0.7
                                MouseArea {
                                    id: clearAppMouse
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        searchInput.text = ""
                                        searchInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: [
                                { id: "all", label: "All" },
                                { id: "pinned", label: "★ Pinned" },
                                { id: "frequent", label: "󰑓 Frequent" }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 26
                                radius: 0
                                color: root.appFilterMode === modelData.id ? Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.22) : Qt.rgba(0, 0, 0, 0.3)
                                border.width: root.appFilterMode === modelData.id ? 1 : 0
                                border.color: root.walColor5
                                Behavior on color { ColorAnimation { duration: 120 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: root.appFilterMode === modelData.id ? root.walColor5 : root.walColor8
                                    font.pixelSize: 10
                                    font.bold: root.appFilterMode === modelData.id
                                    font.family: "JetBrainsMono Nerd Font"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.appFilterMode = modelData.id
                                        root.selectedIndex = 0
                                        appListView.contentY = 0
                                        searchInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.3)
                        radius: 0
                        clip: true

                        ListView {
                            id: appListView
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 3
                            boundsBehavior: Flickable.StopAtBounds
                            currentIndex: root.selectedIndex
                            highlightFollowsCurrentItem: true
                            highlightMoveDuration: 100
                            model: root.filteredApps

                            property real targetContentY: 0
                            property bool animatingScroll: false

                            NumberAnimation {
                                id: appScrollAnim
                                target: appListView
                                property: "contentY"
                                duration: 250
                                easing.type: Easing.OutCubic
                                onFinished: appListView.animatingScroll = false
                            }

                            function smoothScrollTo(newY) {
                                var maxY = Math.max(0, contentHeight - height)
                                newY = Math.max(0, Math.min(newY, maxY))
                                if (animatingScroll) appScrollAnim.stop()
                                animatingScroll = true
                                appScrollAnim.from = contentY
                                appScrollAnim.to = newY
                                targetContentY = newY
                                appScrollAnim.start()
                            }

                            function smoothScrollBy(delta) {
                                var base = animatingScroll ? targetContentY : contentY
                                smoothScrollTo(base + delta)
                            }

                            MouseArea {
                                anchors.fill: parent
                                propagateComposedEvents: true
                                onWheel: function(wheel) {
                                    var step = -wheel.angleDelta.y / 120.0 * 60
                                    appListView.smoothScrollBy(step)
                                }
                                onClicked: function(mouse) { mouse.accepted = false }
                                onPressed: function(mouse) { mouse.accepted = false }
                                onReleased: function(mouse) { mouse.accepted = false }
                            }

                            delegate: Rectangle {
                                width: appListView.width
                                height: 48
                                radius: 0
                                color: {
                                    if (index === root.selectedIndex)
                                        return Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.2)
                                    if (appItemMouse.containsMouse)
                                        return Qt.rgba(1, 1, 1, 0.06)
                                    return "transparent"
                                }
                                Behavior on color { ColorAnimation { duration: 120 } }

                                Rectangle {
                                    visible: index === root.selectedIndex
                                    width: 3
                                    height: parent.height
                                    radius: 0
                                    color: root.walColor5
                                    anchors.left: parent.left
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    anchors.topMargin: 6
                                    anchors.bottomMargin: 6
                                    spacing: 10

                                    Rectangle {
                                        width: 32
                                        height: 32
                                        radius: 0
                                        color: Qt.rgba(0, 0, 0, 0.25)
                                        Image {
                                            anchors.centerIn: parent
                                            width: 22
                                            height: 22
                                            source: {
                                                var icon = modelData.icon
                                                if (!icon || icon === "") return "image://icon/application-x-executable"
                                                if (icon.indexOf("/") === 0) return "file://" + icon
                                                return "image://icon/" + icon
                                            }
                                            fillMode: Image.PreserveAspectFit
                                            asynchronous: true
                                            cache: true
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.name
                                            color: index === root.selectedIndex ? root.walColor5 : root.walForeground
                                            font.pixelSize: 13
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.bold: index === root.selectedIndex
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.exec
                                            color: root.walColor8
                                            font.pixelSize: 9
                                            font.family: "JetBrainsMono Nerd Font"
                                            elide: Text.ElideRight
                                            opacity: 0.75
                                        }
                                    }

                                    Rectangle {
                                        property int count: root.appUsage[modelData.name] || 0
                                        visible: count > 0
                                        width: usageLbl.implicitWidth + 10
                                        height: 18
                                        radius: 0
                                        color: Qt.rgba(0, 0, 0, 0.35)
                                        Text {
                                            id: usageLbl
                                            anchors.centerIn: parent
                                            text: parent.count + "×"
                                            color: root.walColor8
                                            font.pixelSize: 9
                                            font.family: "JetBrainsMono Nerd Font"
                                        }
                                    }

                                    Rectangle {
                                        property bool isFav: Boolean(root.appFavorites[modelData.name])
                                        visible: isFav || appItemMouse.containsMouse || pinMa.containsMouse || index === root.selectedIndex
                                        width: 24
                                        height: 24
                                        radius: 0
                                        z: 2
                                        color: pinMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                                        Text {
                                            anchors.centerIn: parent
                                            text: parent.isFav ? "★" : "☆"
                                            color: parent.isFav ? root.walColor4 : root.walColor8
                                            font.pixelSize: 13
                                            font.family: "JetBrainsMono Nerd Font"
                                        }
                                        MouseArea {
                                            id: pinMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.toggleAppFavorite(modelData.name)
                                        }
                                    }

                                    Text {
                                        visible: index === root.selectedIndex
                                        text: "↵"
                                        color: root.walColor5
                                        font.pixelSize: 14
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.bold: true
                                    }
                                }

                                MouseArea {
                                    id: appItemMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    z: -1
                                    onClicked: root.launchApp(modelData)
                                    onContainsMouseChanged: {
                                        if (containsMouse) root.selectedIndex = index
                                    }
                                }
                            }
                            ScrollBar.vertical: ScrollBar {
                                active: true
                                width: 4
                                policy: ScrollBar.AsNeeded
                            }
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 10
                            visible: root.filteredApps.length === 0

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.appFilterMode === "pinned" ? "No pinned apps yet (click ☆)" : "No matching apps"
                                color: root.walColor8
                                font.pixelSize: 12
                                font.family: "JetBrainsMono Nerd Font"
                            }

                            Rectangle {
                                visible: searchInput.text.trim() !== ""
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: runCmdLbl.implicitWidth + 20
                                height: 30
                                radius: 0
                                color: runCmdMa.containsMouse ? Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.3) : Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.16)
                                border.width: 1
                                border.color: root.walColor5

                                Text {
                                    id: runCmdLbl
                                    anchors.centerIn: parent
                                    text: "Run \"" + searchInput.text.trim() + "\" ↵"
                                    color: root.walColor5
                                    font.pixelSize: 11
                                    font.bold: true
                                    font.family: "JetBrainsMono Nerd Font"
                                }

                                MouseArea {
                                    id: runCmdMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.runCustomCommand(searchInput.text)
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        color: Qt.rgba(0, 0, 0, 0.3)
                        radius: 0
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            Text { text: "↑↓ nav"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                            Item { Layout.fillWidth: true }
                            Text { text: "↵ launch"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                            Item { Layout.fillWidth: true }
                            Text { text: "★ pin"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                            Item { Layout.fillWidth: true }
                            Text { text: "tab walls"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                        }
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10
                    visible: root.activeTab === 1
                    opacity: root.activeTab === 1 ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: Qt.rgba(0, 0, 0, 0.35)
                        radius: 0
                        border.width: wallSearchInput.activeFocus ? 1 : 0
                        border.color: root.walColor13
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8
                            Text {
                                text: "󰍉"
                                color: root.walColor8
                                font.pixelSize: 14
                                font.family: "JetBrainsMono Nerd Font"
                            }
                            TextInput {
                                id: wallSearchInput
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: root.walForeground
                                font.pixelSize: 13
                                font.family: "JetBrainsMono Nerd Font"
                                verticalAlignment: TextInput.AlignVCenter
                                selectByMouse: true
                                clip: true
                                Text {
                                    text: "Search wallpapers..."
                                    color: root.walColor8
                                    visible: !parent.text
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    font: parent.font
                                    opacity: 0.65
                                }
                                onTextChanged: {
                                    root.wallSearchTerm = text.toLowerCase()
                                    root.wallSelectedIndex = 0
                                    wallGridView.contentY = 0
                                    root.touchPanelActivity()
                                }
                                Keys.onPressed: function(event) {
                                    var cols = 3
                                    var total = root.filteredWallpapers.length
                                    if (event.key === Qt.Key_Right) {
                                        root.wallSelectedIndex = Math.min(root.wallSelectedIndex + 1, total - 1)
                                        wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Left) {
                                        root.wallSelectedIndex = Math.max(root.wallSelectedIndex - 1, 0)
                                        wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Down) {
                                        root.wallSelectedIndex = Math.min(root.wallSelectedIndex + cols, total - 1)
                                        wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Up) {
                                        root.wallSelectedIndex = Math.max(root.wallSelectedIndex - cols, 0)
                                        wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                        if (total > 0 && root.wallSelectedIndex >= 0 && root.wallSelectedIndex < total)
                                            root.applyWallpaper(root.filteredWallpapers[root.wallSelectedIndex])
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_R && (event.modifiers & Qt.ControlModifier)) {
                                        root.applyRandomWallpaper()
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Escape) {
                                        root.launcherVisible = false
                                        wallSearchInput.text = ""
                                        event.accepted = true
                                    } else if (event.key === Qt.Key_Tab) {
                                        root.activeTab = 0
                                        searchInput.forceActiveFocus()
                                        event.accepted = true
                                    }
                                }
                            }
                            Text {
                                visible: wallSearchInput.text.length > 0
                                text: "󰅖"
                                color: root.walColor8
                                font.pixelSize: 12
                                font.family: "JetBrainsMono Nerd Font"
                                opacity: clearWallMouse.containsMouse ? 1.0 : 0.7
                                MouseArea {
                                    id: clearWallMouse
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        wallSearchInput.text = ""
                                        wallSearchInput.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: root.walApplying ? "Applying theme..." : (root.filteredWallpapers.length + " wallpapers")
                            color: root.walApplying ? root.walColor2 : root.walColor8
                            font.pixelSize: 10
                            font.bold: root.walApplying
                            font.family: "JetBrainsMono Nerd Font"
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            width: randomRow.implicitWidth + 14
                            height: 26
                            radius: 0
                            color: randomMa.containsMouse ? Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.25) : Qt.rgba(0, 0, 0, 0.35)
                            border.width: 1
                            border.color: Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.45)

                            Row {
                                id: randomRow
                                anchors.centerIn: parent
                                spacing: 5
                                Text { text: "󰒟"; color: root.walColor13; font.pixelSize: 11; font.family: "JetBrainsMono Nerd Font" }
                                Text { text: "Random"; color: root.walColor13; font.pixelSize: 10; font.bold: true; font.family: "JetBrainsMono Nerd Font" }
                            }

                            MouseArea {
                                id: randomMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.applyRandomWallpaper()
                            }
                        }

                        Rectangle {
                            width: 26
                            height: 26
                            radius: 0
                            color: refreshWallMa.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.35)
                            Text {
                                anchors.centerIn: parent
                                text: "󰑐"
                                color: root.walForeground
                                font.pixelSize: 12
                                font.family: "JetBrainsMono Nerd Font"
                            }
                            MouseArea {
                                id: refreshWallMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.loadWallpapers()
                            }
                        }
                    }

                    Rectangle {
                        id: previewCard
                        property var selectedWall: (root.filteredWallpapers.length > 0 && root.wallSelectedIndex >= 0 && root.wallSelectedIndex < root.filteredWallpapers.length) ? root.filteredWallpapers[root.wallSelectedIndex] : null
                        property bool isCurrent: selectedWall !== null && selectedWall.path === root.currentWallpaper
                        visible: selectedWall !== null
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: 0
                        color: Qt.rgba(0, 0, 0, 0.35)
                        border.width: 1
                        border.color: isCurrent ? root.walColor2 : Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.35)

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 10

                            Image {
                                Layout.preferredWidth: 104
                                Layout.fillHeight: true
                                source: previewCard.selectedWall ? ("file://" + previewCard.selectedWall.path) : ""
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    Layout.fillWidth: true
                                    text: previewCard.selectedWall ? previewCard.selectedWall.name : ""
                                    color: root.walForeground
                                    font.pixelSize: 11
                                    font.bold: true
                                    font.family: "JetBrainsMono Nerd Font"
                                    elide: Text.ElideMiddle
                                }
                                Rectangle {
                                    width: applyPrevLbl.implicitWidth + 16
                                    height: 24
                                    radius: 0
                                    color: previewCard.isCurrent ? Qt.rgba(root.walColor2.r, root.walColor2.g, root.walColor2.b, 0.2) : (applyPrevMa.containsMouse ? Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.35) : Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.18))
                                    border.width: 1
                                    border.color: previewCard.isCurrent ? root.walColor2 : root.walColor13

                                    Text {
                                        id: applyPrevLbl
                                        anchors.centerIn: parent
                                        text: root.walApplying ? "Applying..." : (previewCard.isCurrent ? "󰄬 Active" : "Apply ↵")
                                        color: previewCard.isCurrent ? root.walColor2 : root.walColor13
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.family: "JetBrainsMono Nerd Font"
                                    }

                                    MouseArea {
                                        id: applyPrevMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (previewCard.selectedWall) root.applyWallpaper(previewCard.selectedWall)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Qt.rgba(0, 0, 0, 0.3)
                        radius: 0
                        clip: true

                        GridView {
                            id: wallGridView
                            anchors.fill: parent
                            anchors.margins: 8
                            cellWidth: Math.floor(width / 3)
                            cellHeight: cellWidth * 0.65 + 28
                            boundsBehavior: Flickable.StopAtBounds
                            clip: true
                            cacheBuffer: 400
                            model: root.filteredWallpapers

                            property real targetContentY: 0
                            property bool animatingScroll: false

                            NumberAnimation {
                                id: wallScrollAnim
                                target: wallGridView
                                property: "contentY"
                                duration: 250
                                easing.type: Easing.OutCubic
                                onFinished: wallGridView.animatingScroll = false
                            }

                            function smoothScrollTo(newY) {
                                var maxY = Math.max(0, contentHeight - height)
                                newY = Math.max(0, Math.min(newY, maxY))
                                if (animatingScroll) wallScrollAnim.stop()
                                animatingScroll = true
                                wallScrollAnim.from = contentY
                                wallScrollAnim.to = newY
                                targetContentY = newY
                                wallScrollAnim.start()
                            }

                            function smoothScrollBy(delta) {
                                var base = animatingScroll ? targetContentY : contentY
                                smoothScrollTo(base + delta)
                            }

                            MouseArea {
                                anchors.fill: parent
                                propagateComposedEvents: true
                                onWheel: function(wheel) {
                                    var step = -wheel.angleDelta.y / 120.0 * (wallGridView.cellHeight * 0.6)
                                    wallGridView.smoothScrollBy(step)
                                }
                                onClicked: function(mouse) { mouse.accepted = false }
                                onPressed: function(mouse) { mouse.accepted = false }
                                onReleased: function(mouse) { mouse.accepted = false }
                            }

                            delegate: Item {
                                width: wallGridView.cellWidth
                                height: wallGridView.cellHeight
                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    radius: 0
                                    color: {
                                        if (index === root.wallSelectedIndex)
                                            return Qt.rgba(root.walColor13.r, root.walColor13.g, root.walColor13.b, 0.25)
                                        if (wallItemMouse.containsMouse)
                                            return Qt.rgba(1, 1, 1, 0.08)
                                        return Qt.rgba(0, 0, 0, 0.25)
                                    }
                                    border.width: {
                                        if (modelData.path === root.currentWallpaper) return 2
                                        if (index === root.wallSelectedIndex) return 1
                                        return 0
                                    }
                                    border.color: modelData.path === root.currentWallpaper ? root.walColor2 : root.walColor13
                                    Behavior on color { ColorAnimation { duration: 120 } }
                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 4
                                        spacing: 2
                                        Item {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            Rectangle {
                                                anchors.fill: parent
                                                radius: 0
                                                color: Qt.rgba(0.3, 0.3, 0.3, 0.3)
                                                visible: wallThumbImage.status !== Image.Ready
                                            }
                                            Image {
                                                id: wallThumbImage
                                                anchors.fill: parent
                                                property string thumbHash: (root.wallpaperHashes && root.wallpaperHashes[modelData.path]) ? root.wallpaperHashes[modelData.path] : ""
                                                source: thumbHash ? "file://" + Quickshell.env("HOME") + "/.cache/wallpaper-thumbs/" + thumbHash + ".jpg" : ""
                                                fillMode: Image.PreserveAspectCrop
                                                smooth: false
                                                asynchronous: true
                                                cache: true
                                                sourceSize.width: 180
                                                sourceSize.height: 120
                                                onStatusChanged: {
                                                    if (status === Image.Error && modelData.path)
                                                        source = "file://" + modelData.path
                                                }
                                            }
                                            Rectangle {
                                                visible: modelData.path === root.currentWallpaper
                                                anchors.top: parent.top
                                                anchors.right: parent.right
                                                anchors.margins: 3
                                                width: 16
                                                height: 16
                                                radius: 0
                                                color: root.walColor2
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "󰄬"
                                                    color: root.walBackground
                                                    font.pixelSize: 10
                                                    font.family: "JetBrainsMono Nerd Font"
                                                }
                                            }
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 20
                                            text: modelData.name
                                            color: {
                                                if (modelData.path === root.currentWallpaper) return root.walColor2
                                                if (index === root.wallSelectedIndex) return root.walColor13
                                                return root.walForeground
                                            }
                                            font.pixelSize: 8
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.bold: index === root.wallSelectedIndex || modelData.path === root.currentWallpaper
                                            elide: Text.ElideMiddle
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                    }
                                    MouseArea {
                                        id: wallItemMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.applyWallpaper(modelData)
                                        onContainsMouseChanged: {
                                            if (containsMouse) root.wallSelectedIndex = index
                                        }
                                    }
                                }
                            }
                            ScrollBar.vertical: ScrollBar {
                                active: true
                                width: 4
                                policy: ScrollBar.AsNeeded
                            }
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: root.wallsLoaded && root.filteredWallpapers.length === 0
                            text: "No wallpapers found"
                            color: root.walColor8
                            font.pixelSize: 14
                            font.family: "JetBrainsMono Nerd Font"
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !root.wallsLoaded && root.wallpaperList.length === 0
                            text: "Loading..."
                            color: root.walColor8
                            font.pixelSize: 13
                            font.family: "JetBrainsMono Nerd Font"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        color: Qt.rgba(0, 0, 0, 0.3)
                        radius: 0
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            Text { text: "←→↑↓ preview"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                            Item { Layout.fillWidth: true }
                            Text { text: "↵ apply"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                            Item { Layout.fillWidth: true }
                            Text { text: "ctrl+r random"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                            Item { Layout.fillWidth: true }
                            Text { text: "tab apps"; color: root.walColor8; font.pixelSize: 9; font.family: "JetBrainsMono Nerd Font"; opacity: 0.75 }
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: root
        function onLauncherVisibleChanged() {
            if (root.launcherVisible) {
                searchInput.text = ""
                wallSearchInput.text = ""
                root.selectedIndex = 0
                root.wallSelectedIndex = 0
                appListView.contentY = 0
                wallGridView.contentY = 0
                loadUsageProc.running = true
                loadFavoritesProc.running = true
                currentWallProc.running = true
                focusDelayTimer.start()
            } else {
                root.setPanelHover("launcher", false)
                searchInput.text = ""
                wallSearchInput.text = ""
                searchInput.focus = false
                wallSearchInput.focus = false
            }
        }
        function onWallSelectedIndexChanged() {
            if (root.activeTab === 1)
                wallGridView.positionViewAtIndex(root.wallSelectedIndex, GridView.Contain)
        }
    }

    Timer {
        id: focusDelayTimer
        interval: 50
        repeat: false
        onTriggered: {
            launcherPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.Exclusive
            exclusiveReleaseTimer.start()
        }
    }

    Timer {
        id: exclusiveReleaseTimer
        interval: 100
        repeat: false
        onTriggered: {
            if (root.activeTab === 0)
                searchInput.forceActiveFocus()
            else {
                if (!root.wallsLoaded) root.loadWallpapers()
                wallSearchInput.forceActiveFocus()
            }
            launcherPanel.WlrLayershell.keyboardFocus = WlrKeyboardFocus.OnDemand
        }
    }
}
