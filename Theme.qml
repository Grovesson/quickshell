import QtQuick

QtObject {
    readonly property color background: "#000000"
    readonly property color text: "#c8c8c8"
    readonly property color warning: "#f26d22"
    readonly property color danger: "#e70012"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 16

    // Use oklch kelvin gradient
    function temperatureColor(temp: real): color {
        if (isNaN(temp))
            return text;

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
}
