import Quickshell
import Quickshell.Io
import QtQuick
import qs

Text {
    id: root

    property bool showYear: false

    text: Qt.formatDate(clock.date, showYear ? "dd.MM.yyyy" : "dd.MM.")
    color: Theme.text
    font.pixelSize: Theme.fontSize
    font.family: Theme.fontFamily

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.showYear = !root.showYear
    }
}
