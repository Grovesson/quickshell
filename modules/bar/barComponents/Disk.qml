import QtQuick
import Quickshell.Io
import qs.theme

Text {
    id: root

    property int utilization: 0

    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    text: `Disk:${utilization}%`
    color: utilization > 80 ? Theme.danger
        : utilization > 60 ? Theme.warning
        : Theme.text

    Process {
        id: diskProc
        command: ["df", "-P", "/"]

        stdout: SplitParser {
            onRead: data => {
                const match = data.match(/(\d+)%\s+\/\s*$/);
                if (match)
                    root.utilization = Number(match[1]);
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: diskProc.running = true
    }
}
