import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: workspaces

    required property Theme barTheme

    spacing: 0

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: workspaceButton

            required property var modelData
            readonly property bool isActive: Hyprland.focusedWorkspace?.id === modelData.id

            // Stop flickering when switching between two empty ws'
            visible: isActive || modelData.toplevels.values.length > 0

            Layout.preferredWidth: workspaceLabel.implicitWidth + 8
            Layout.preferredHeight: 30
            color: modelData.urgent ? workspaces.barTheme.warning : "transparent"

            Text {
                id: workspaceLabel
                anchors.centerIn: parent
                text: workspaceButton.modelData.id.toString()
                color: workspaces.barTheme.text
                font.pixelSize: workspaces.barTheme.fontSize
                font.family: workspaces.barTheme.fontFamily
                font.bold: true
                opacity: workspaceButton.isActive ? 1 : 0.5
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: workspaceButton.isActive ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: workspaceButton.modelData.activate()
            }
        }
    }
}
