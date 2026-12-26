import QtQuick
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root

    implicitWidth: weatherRow.implicitWidth
    implicitHeight: weatherRow.implicitHeight
    color: "transparent"

    readonly property var sample: WeatherData.current

    readonly property var conditions: [
        { codes: [0, 1], icon: "clear_day", night: "clear_night" },
        {
            codes: [2],
            icon: "partly_cloudy_day",
            night: "partly_cloudy_night"
        },
        { codes: [3], icon: "cloudy" },
        { codes: [45, 48], icon: "foggy" },
        { codes: [51, 53, 55], icon: "rainy_light" },
        { codes: [56, 57, 66, 67], icon: "weather_mix" },
        { codes: [61, 63, 65, 80, 81, 82], icon: "rainy" },
        { codes: [71, 73, 75, 77, 85, 86], icon: "snowing" },
        { codes: [95, 97], icon: "thunderstorm" },
        { codes: [96, 99], icon: "weather_hail" }
    ]

    Row {
        id: weatherRow

        anchors.centerIn: parent
        spacing: 4

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.sample !== null
            icon: root.weatherIcon(root.sample)
            font.pixelSize: Theme.iconSize * 1.5
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.fontFamilyDisplay
            font.pixelSize: Theme.fontSize
            color: Theme.text
            text: root.sample
                ? `${Math.round(root.sample.temperature_2m)}°`
                : "N/A"
        }
    }

    function weatherIcon(sample: var): string {
        if (!sample)
            return "";

        const condition = conditions.find(
            entry => entry.codes.includes(sample.weather_code)
        );
        const dayIcon = condition?.icon ?? "thermostat";

        return sample.is_day === 0 ? (condition?.night ?? dayIcon) : dayIcon;
    }
}