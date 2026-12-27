import QtQuick
import qs.theme

Text {
    id: root

    required property string icon

    property int iconSize: Theme.fontSize
    property color iconColor: Theme.text

    property bool filled: false
    property real fill: filled ? 1 : 0 // FILL: 0 to 1
    property int weight: 400 // wght: 100 to 700
    property int grade: 0 // GRAD: -25 to 200
    property int opticalSize: Math.max(20, Math.min(48, iconSize)) // opsz

    text: icon
    textFormat: Text.PlainText
    color: iconColor

    font.family: "Material Symbols Rounded" // Font style
    font.pixelSize: iconSize
    font.variableAxes: ({
            // Rounded to 0.1 steps to limit glyph caching during animation
            "FILL": Math.round(root.fill * 10) / 10,
            "wght": root.weight,
            "GRAD": root.grade,
            "opsz": root.opticalSize
        })

    renderType: Text.QtRendering
    renderTypeQuality: Text.VeryHighRenderTypeQuality
    
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter

    Behavior on fill {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }
}