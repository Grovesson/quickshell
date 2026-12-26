pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property var current: null
    property var activeRequest: null
    property var geocodes: Object.create(null)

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

        const settings = { City: "", Location: "" };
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

        const url = "https://geocoding-api.open-meteo.com/v1/search"
            + `?count=1&name=${encodeURIComponent(place)}`;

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
        const url = "https://api.open-meteo.com/v1/forecast"
            + `?latitude=${lat}&longitude=${lon}`
            + "&current=temperature_2m,weather_code,is_day";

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
            if (request.readyState !== XMLHttpRequest.DONE
                    || root.activeRequest !== request)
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
}