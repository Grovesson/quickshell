import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import qs.theme

RowLayout {
    id: info
    property int memUtil: 0
    property int diskUtil: 0
    spacing: 8
    function usageColor(percent: real): color {
        if (percent > 80)
            return Theme.danger;
        if (percent > 60)
            return Theme.warning;
        return Theme.text;
    }

    Text {
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        text: `Mem:${info.memUtil}%`
        color: info.usageColor(info.memUtil)
    }

    Text {
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        text: `Disk:${info.diskUtil}%`
        color: info.usageColor(info.diskUtil)
    }

    Process {
        id: memProc
        command: ["free", "-k"]

        stdout: SplitParser {
            onRead: data => {
                const match = data.match(/^Mem:\s+(\d+)\s+(\d+)/);
                if (match && Number(match[1]) > 0) {
                    info.memUtil = Math.round(100 * Number(match[2]) / Number(match[1]));
                }
            }
        }
    }

    Process {
        id: diskProc
        command: ["df", "-P", "/"]

        stdout: SplitParser {
            onRead: data => {
                const match = data.match(/(\d+)%\s+\/\s*$/);
                if (match)
                    info.diskUtil = Number(match[1]);
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            memProc.running = true;
            diskProc.running = true;
        }
    }
}
