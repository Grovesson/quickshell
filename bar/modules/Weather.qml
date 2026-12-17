import Quickshell.Io
import QtQuick
import qs

Text {
    id: weather

    // Use oklch kelvin gradient
    function temperatureColor(temp: real): color {
        if (isNaN(temp))
            return Theme.text;

        const t = Math.max(-1, Math.min(1, temp / 30));
        const cold = t < 0;

        const lightness = 0.85;
        const chroma = Math.abs(t) * (cold ? 0.07 : 0.09);
        const hue = (cold ? 250 : 55) * Math.PI / 180;

        const a = chroma * Math.cos(hue);
        const b = chroma * Math.sin(hue);

        // OKLab → linear sRGB
        const l = Math.pow(lightness + 0.396338 * a + 0.215804 * b, 3);
        const m = Math.pow(lightness - 0.105561 * a - 0.063854 * b, 3);
        const s = Math.pow(lightness - 0.089484 * a - 1.291486 * b, 3);

        return Qt.rgba(encodeSrgb(4.076742 * l - 3.307712 * m + 0.230970 * s), encodeSrgb(-1.268438 * l + 2.609757 * m - 0.341319 * s), encodeSrgb(-0.004196 * l - 0.703419 * m + 1.707615 * s), 1);
    }

    function encodeSrgb(value: real): real {
        const v = Math.max(0, Math.min(1, value));
        return v <= 0.0031308 ? 12.92 * v : 1.055 * Math.pow(v, 1 / 2.4) - 0.055;
    }
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    text: "..."
    color: weather.temperatureColor(parseFloat(weather.text))

    Process {
        id: weatherProc

        command: ["curl", "-fsS", "--max-time", "15", "wttr.in/Kangasala?format=%t&m"]

        stdout: StdioCollector {
            id: response

            onStreamFinished: {
                const value = response.text.trim();
                if (value && !value.includes("<") && !value.includes("Unknown")) {
                    weather.text = value;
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
