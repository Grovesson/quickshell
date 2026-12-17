import Quickshell
import QtQuick

Readout {
    id: root

    property bool expanded: false

    text: {
        const now = clock.date;
        if (!root.expanded)
            return Qt.formatDateTime(now, "dd.MM. hh:mm");

        const weekdays = ["Su", "Ma", "Ti", "Ke", "To", "Pe", "La"];
        const day = weekdays[now.getDay()];
        const date = Qt.formatDateTime(now, "d.M.yyyy");
        const time = Qt.formatDateTime(now, "h:mm:ss");

        return `${day} ${date}[Vk.${root.isoWeek(now)}] Klo ${time}`;
    }

    function isoWeek(date: date): int {
        // The week's Thursday determines its ISO year. Use UTC to avoid DST.
        const thursday = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
        const weekday = (thursday.getUTCDay() + 6) % 7;
        thursday.setUTCDate(thursday.getUTCDate() + 3 - weekday);

        const yearStart = Date.UTC(thursday.getUTCFullYear(), 0, 1);
        return 1 + Math.floor((thursday.getTime() - yearStart) / 604800000);
    }

    SystemClock {
        id: clock
        precision: root.expanded ? SystemClock.Seconds : SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.expanded = !root.expanded
    }
}
