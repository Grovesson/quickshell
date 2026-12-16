import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: info

    property int memUtil: 0
    property int diskUtil: 0
    property int volumeLevel: 0
    property string kernelVersion: "Linux"

    Process {
        command: ["uname", "-r"]
        stdout: SplitParser {
            onRead: data => {
                const version = data.trim();
                if (version)
                    info.kernelVersion = version;
            }
        }

        Component.onCompleted: running = true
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

    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

        stdout: SplitParser {
            onRead: data => {
                const match = data.match(/Volume:\s*([\d.]+)/);
                if (match)
                    info.volumeLevel = Math.round(Number(match[1]) * 100);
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
            volProc.running = true;
        }
    }
}
