import Quickshell.Io
import QtQuick
import qs.theme

Text {
    id: gpu

    // text: `GPU:${utilization}%/${temperature}°C`
    text: `GPU:${utilization}%`
    color: gpu.temperature > 80 ? Theme.danger : gpu.temperature > 60 ? Theme.warning : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    property int utilization: 0
    property int temperature: 0

    Process {
        id: usageProc
        command: ["sh", "-c", "cat /sys/class/drm/card*/device/gpu_busy_percent | head -1"]

        stdout: SplitParser {
            onRead: data => {
                const value = parseInt(data, 10);
                if (!isNaN(value))
                    gpu.utilization = value;
            }
        }
    }

    Process {
        id: tempProc
        command: ["sh", "-c", "for d in /sys/class/hwmon/hwmon*; do " + "[ \"$(cat \"$d/name\")\" = amdgpu ] && " + "cat \"$d/temp1_input\" && break; done"]

        stdout: SplitParser {
            onRead: data => {
                const value = parseInt(data, 10);
                if (!isNaN(value))
                    gpu.temperature = Math.round(value / 1000);
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            usageProc.running = true;
            tempProc.running = true;
        }
    }
}
