import Quickshell.Io
import QtQuick
import qs.theme

Text {
    id: cpu

    // text: `CPU:${utilization}%/${temperature}°C`
    text: `CPU:${utilization}%`
    color: cpu.temperature > 90 ? Theme.danger : cpu.temperature > 60 ? Theme.warning : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    property int utilization: 0
    property int temperature: 0

    property real lastIdle: 0
    property real lastTotal: 0

    Process {
        id: usageProc
        command: ["head", "-n", "1", "/proc/stat"]

        stdout: SplitParser {
            onRead: data => {
                const ticks = data.trim().split(/\s+/).slice(1, 9).map(Number);
                const idle = ticks[3] + ticks[4];
                const total = ticks.reduce((sum, tick) => sum + tick, 0);
                const totalDiff = total - cpu.lastTotal;

                if (cpu.lastTotal > 0 && totalDiff > 0) {
                    const idleDiff = idle - cpu.lastIdle;
                    cpu.utilization = Math.round(100 * (totalDiff - idleDiff) / totalDiff);
                }

                cpu.lastIdle = idle;
                cpu.lastTotal = total;
            }
        }
    }

    Process {
        id: tempProc
        command: ["sh", "-c", "for d in /sys/class/hwmon/hwmon*; do " + "[ \"$(cat \"$d/name\")\" = k10temp ] && " + "cat \"$d/temp1_input\" && break; done"]

        stdout: SplitParser {
            onRead: data => {
                const value = parseInt(data, 10);
                if (!isNaN(value))
                    cpu.temperature = Math.round(value / 1000);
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
