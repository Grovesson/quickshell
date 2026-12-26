import Quickshell
import QtQuick
import qs.theme

Text {
    text: clock.date.toLocaleString(Qt.locale("fi_FI"), "ddd dd MMM hh.mm")
    color: Theme.text
    font.family: Theme.fontFamilyDisplay
    font.pixelSize: Theme.fontSize

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
