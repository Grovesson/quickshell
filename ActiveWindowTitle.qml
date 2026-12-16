import QtQuick
import Quickshell.Hyprland

Text {
    required property Theme barTheme

    text: {
        const workspace = Hyprland.focusedWorkspace;
        if (!workspace || workspace.toplevels.values.length === 0)
            return "";

        return Hyprland.activeToplevel?.title ?? "";
    }
    textFormat: Text.PlainText
    color: barTheme.text
    font.pixelSize: barTheme.fontSize
    font.family: barTheme.fontFamily
    font.bold: true

    horizontalAlignment: Text.AlignHCenter
    elide: Text.ElideRight
    maximumLineCount: 1
}
