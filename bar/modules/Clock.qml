import Quickshell
import QtQuick
import qs

Text {
    id: root
    property bool expanded: false
    text: Qt.formatDateTime(clock.date, root.expanded ? "dd.MM.yyyy hh:mm:ss" : "dd.MM. hh:mm")
    color: Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    SystemClock {
        id: clock
        precision: root.expanded ? SystemClock.Seconds : SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded
    }
}
