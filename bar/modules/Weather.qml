import Quickshell
import Quickshell.Io
import QtQuick
import qs

Rectangle {
    id: root

    implicitWidth: label.implicitWidth + 12
    implicitHeight: label.implicitHeight + 4
    radius: 4
    color: "transparent"

    property var current: null
    property var activeRequest: null
    property var geocodes: Object.create(null)

    readonly property var conditions: [
        {
            key: "clear",
            codes: [0, 1],
            icon: "☀️",
            night: "🌙"
        },
        {
            key: "partlyCloudy",
            codes: [2],
            icon: "⛅"
        },
        {
            key: "overcast",
            codes: [3],
            icon: "☁️"
        },
        {
            key: "fog",
            codes: [45, 48],
            icon: "🌫️"
        },
        {
            key: "drizzle",
            codes: [51, 53, 55],
            icon: "🌦️"
        },
        {
            key: "freezingRain",
            codes: [56, 57, 66, 67],
            icon: "🧊"
        },
        {
            key: "rain",
            codes: [61, 63, 65, 80, 81, 82],
            icon: "🌧️"
        },
        {
            key: "snow",
            codes: [71, 73, 75, 77, 85, 86],
            icon: "🌨️"
        },
        {
            key: "storm",
            codes: [95, 97],
            icon: "⛈️"
        },
        {
            key: "hail",
            codes: [96, 99],
            icon: "⚡"
        }
    ]

    // First matching upper limit wins. Limits use the displayed integer.
    // Set extra to "" or omit it to show just the condition icon.
    readonly property var temperatureBands: [
        {
            max: -15,
            extra: "🥶"
        },
        {
            max: -1
        },
        {
            max: 24
        },
        {
            max: 29
        },
        {
            max: Infinity,
            extra: "🥵"
        }
    ]

    Text {
        id: label

        anchors.centerIn: parent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        color: current ? temperatureColor(current.temperature_2m) : Theme.text
        text: root.current ? root.weatherLabel() : "—"
    }

    FileView {
        id: locationFile

        path: Quickshell.shellDir + "/location.conf"
        onLoaded: Qt.callLater(root.refresh)
    }

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: requestTimeout

        interval: 15000
        onTriggered: {
            const request = root.activeRequest;
            root.activeRequest = null;
            if (request)
                request.abort();
        }
    }

    function refresh() {
        if (activeRequest || !locationFile.loaded)
            return;

        const settings = {
            City: "",
            Location: ""
        };
        for (const line of locationFile.text().split("\n")) {
            const match = line.match(/^\s*(City|Location)\s*=\s*(.*?)\s*$/);
            if (match)
                settings[match[1]] = match[2];
        }

        fetchPlace(settings.Location || settings.City, settings.City);
    }

    function fetchPlace(place: string, fallback: string) {
        if (!place)
            return;

        const parts = place.split(",").map(part => part.trim());
        if (parts.length === 2 && parts[0] && parts[1]) {
            const lat = Number(parts[0]);
            const lon = Number(parts[1]);
            if (Math.abs(lat) <= 90 && Math.abs(lon) <= 180) {
                fetchWeather(lat, lon);
                return;
            }
        }

        const cached = geocodes[place];
        if (cached) {
            fetchWeather(cached.latitude, cached.longitude);
            return;
        }

        const url = "https://geocoding-api.open-meteo.com/v1/search" + `?count=1&name=${encodeURIComponent(place)}`;

        getJson(url, data => {
            const result = data?.results?.[0];
            if (result) {
                root.geocodes[place] = result;
                root.fetchWeather(result.latitude, result.longitude);
            } else if (fallback && fallback !== place) {
                root.fetchPlace(fallback, "");
            }
        });
    }

    function fetchWeather(lat: real, lon: real) {
        const url = "https://api.open-meteo.com/v1/forecast" + `?latitude=${lat}&longitude=${lon}` + "&current=temperature_2m,weather_code,is_day";

        getJson(url, data => {
            const sample = data?.current;
            if (typeof sample?.temperature_2m === "number")
                root.current = sample;
        });
    }

    function getJson(url: string, done: var) {
        const request = new XMLHttpRequest();
        request.open("GET", url);
        root.activeRequest = request;

        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE || root.activeRequest !== request)
                return;

            requestTimeout.stop();
            root.activeRequest = null;

            let data = null;
            if (request.status === 200) {
                try {
                    data = JSON.parse(request.responseText);
                } catch (error) {
                    console.warn("Weather: invalid JSON:", error);
                }
            }
            done(data);
        };

        requestTimeout.restart();
        request.send();
    }

    function weatherLabel(): string {
        const degrees = Math.round(current.temperature_2m);
        const band = temperatureBands.find(entry => degrees <= entry.max);
        const condition = conditions.find(entry => entry.codes.includes(current.weather_code)) ?? {
            key: "unknown",
            icon: "🌡️"
        };

        const defaultIcon = current.is_day === 0 ? condition.night ?? condition.icon : condition.icon;
        const icon = band.icons?.[condition.key] ?? defaultIcon;

        return [icon, band.extra, `${degrees}°C`].filter(Boolean).join(" ");
    }

    function temperatureColor(temp: real): color {
        const t = Math.max(-1, Math.min(1, temp / 30));
        const chroma = Math.abs(t) * (t < 0 ? 0.07 : 0.09);
        const hue = (t < 0 ? 250 : 55) * Math.PI / 180;
        const a = chroma * Math.cos(hue);
        const b = chroma * Math.sin(hue);

        const l = (0.85 + 0.396338 * a + 0.215804 * b) ** 3;
        const m = (0.85 - 0.105561 * a - 0.063854 * b) ** 3;
        const s = (0.85 - 0.089484 * a - 1.291486 * b) ** 3;

        return Qt.rgba(encodeSrgb(4.076742 * l - 3.307712 * m + 0.230970 * s), encodeSrgb(-1.268438 * l + 2.609757 * m - 0.341319 * s), encodeSrgb(-0.004196 * l - 0.703419 * m + 1.707615 * s), 1);
    }

    function encodeSrgb(value: real): real {
        const v = Math.max(0, Math.min(1, value));
        return v <= 0.0031308 ? 12.92 * v : 1.055 * v ** (1 / 2.4) - 0.055;
    }
}
