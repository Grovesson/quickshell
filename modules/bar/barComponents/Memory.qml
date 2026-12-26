import QtQuick
import Quickshell.Io
import qs.theme

Text {
    id: root

    property int utilization: 0

    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    text: `Mem:${utilization}%`
    color: utilization > 80 ? Theme.danger : utilization > 60 ? Theme.warning : Theme.text

    Process {
        id: memProc
        command: ["free", "-k"]

        stdout: SplitParser {
            onRead: data => {
                const match = data.match(/^Mem:\s+(\d+)\s+(\d+)/);
                if (!match)
                    return;

                const total = Number(match[1]);
                const used = Number(match[2]);
                if (total > 0)
                    root.utilization = Math.round(100 * used / total);
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: memProc.running = true
    }
}
