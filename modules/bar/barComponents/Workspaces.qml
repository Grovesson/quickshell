import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
    id: workspaces
    spacing: 0

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: workspaceButton

            required property var modelData
            readonly property bool isActive: Hyprland.focusedWorkspace?.id === modelData.id

            // Stop flickering when switching between two empty ws'
            visible: isActive || modelData.toplevels.values.length > 0
            Layout.preferredWidth: workspaceLabel.implicitWidth + 6
            height: Theme.fontSize * 2
            color: "transparent"

            Text {
                id: workspaceLabel
                anchors.centerIn: parent
                text: workspaceButton.modelData.id.toString()
                color: modelData.urgent ? Theme.warning : Theme.text
                font.pixelSize: Theme.fontSize
                font.family: "SF Pro Mono"
                font {
                    weight: 600
                }
                opacity: workspaceButton.isActive || modelData.urgent ? 1 : 0.5
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: workspaceButton.isActive ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: workspaceButton.modelData.activate()
            }
        }
    }
}
