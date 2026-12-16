import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: weather

    property string weatherText: "..."
    readonly property real temperature: parseFloat(weatherText)

    Process {
        id: weatherProc

        command: ["curl", "-fsS", "--max-time", "15", "wttr.in/Kangasala?format=%t&m"]

        stdout: StdioCollector {
            id: response

            onStreamFinished: {
                const value = response.text.trim();
                if (value && !value.includes("<") && !value.includes("Unknown")) {
                    weather.weatherText = value;
                }
            }
        }
    }

    Timer {
        interval: 600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: weatherProc.running = true
    }
}
