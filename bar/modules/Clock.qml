import Quickshell
import Quickshell.Io
import QtQuick
import qs

Text {
    id: root

    property bool secondsPinned: false
    readonly property bool showSeconds: secondsPinned || mouse.containsMouse

    text: Qt.formatTime(clock.date, showSeconds ? "hh:mm:ss" : "hh:mm")
    color: Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    SystemClock {
        id: clock

        precision: root.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.secondsPinned = !root.secondsPinned
    }
}
