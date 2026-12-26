import QtQuick
import qs.theme

Text {
    property string icon: ""
    property bool filled: false

    text: icon
    color: Theme.text
    font {
        family: "Material Symbols Rounded"
        variableAxes: filled ? Theme.iconAxesFilled : Theme.iconAxesFilled
    }
    renderTypeQuality: Text.HighRenderTypeQuality
}