import QtQuick
import Quickshell.Hyprland
import qs.theme

Text {

    text: {
        const workspace = Hyprland.focusedWorkspace;
        if (!workspace || workspace.toplevels.values.length === 0)
            return "";

        return Hyprland.activeToplevel?.title ?? "";
    }
    textFormat: Text.PlainText
    color: Theme.text
    font.pixelSize: Theme.fontSize
    font.family: Theme.fontFamily

    horizontalAlignment: Text.AlignHCenter
    elide: Text.ElideRight
    maximumLineCount: 1
}
