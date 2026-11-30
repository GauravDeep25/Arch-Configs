import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: osdWin
    visible: root.osdVisible
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    anchors { top: true }
    margins { top: 42 }
    implicitWidth: 240
    implicitHeight: 46
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: Qt.rgba(root.walBackground.r, root.walBackground.g, root.walBackground.b, 0.78)
        border.width: 1
        border.color: Qt.rgba(root.walColor5.r, root.walColor5.g, root.walColor5.b, 0.35)

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 10

            Text {
                text: {
                    if (root.osdType === "brightness") {
                        if (root.osdValue < 30) return "󰃞"
                        if (root.osdValue < 70) return "󰃟"
                        return "󰃠"
                    }
                    if (root.osdMuted || root.osdValue === 0) return "󰝟"
                    if (root.osdValue < 50) return "󰖀"
                    return "󰕾"
                }
                color: root.osdType === "brightness" ? root.walColor13 : (root.osdMuted ? root.walColor8 : root.walColor5)
                font.pixelSize: 18
                font.family: "JetBrainsMono Nerd Font"
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 2
                color: Qt.rgba(0, 0, 0, 0.4)

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(100, root.osdValue)) / 100
                    height: parent.height
                    radius: 2
                    color: root.osdType === "brightness" ? root.walColor13 : (root.osdMuted ? root.walColor8 : root.walColor5)
                    Behavior on width { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                }
            }

            Text {
                Layout.preferredWidth: 36
                horizontalAlignment: Text.AlignRight
                text: root.osdMuted && root.osdType === "volume" ? "mute" : (root.osdValue + "%")
                color: root.walForeground
                font.pixelSize: 11
                font.bold: true
                font.family: "JetBrainsMono Nerd Font"
            }
        }
    }
}
