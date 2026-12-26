import QtQuick
import Quickshell
import Quickshell.Wayland
import qs

Variants {
    id: root

    required property url imageSource

    model: Quickshell.screens

    PanelWindow {
        required property var modelData

        screen: modelData
        color: Theme.background
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quickshell-wallpaper"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        mask: Region {}

        Image {
            anchors.fill: parent
            source: root.imageSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            clip: true
        }
    }
}
