pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property color background: "#000000"
    readonly property color backgroundAccent: "#1c1c1c"
    readonly property color text: "#c8c8c8"
    readonly property color accent: "#44a8da"
    readonly property color launcherSelectedBackground: "#2c2c2c"
    readonly property color launcherSelectedText: "#111827"
    readonly property color warning: "#F56332"
    readonly property color danger: "#EE1A26"
    readonly property string fontFamily: "SF Pro Text" // otf-san-francisco
    readonly property string fontFamilyDisplay: "SF Pro Display" // otf-san-francisco
    readonly property int fontSize: 16
    readonly property int barHeight: 32
    readonly property int fontLight: 300
    readonly property int fontMedium: 400
    readonly property int fontHeavy: 600
    readonly property int iconSize: 18
    readonly property var iconAxes: ({"FILL": 0, "wght": 700, "GRAD": 0, "opsz": 200})
    readonly property var iconAxesFilled: ({"FILL": 1, "wght": 600, "GRAD": 0, "opsz": 200})

}
