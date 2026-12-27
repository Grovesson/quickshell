pragma Singleton

import Quickshell
import QtQuick

Singleton {
  id: root

  // Helsinki, change to your location
  readonly property real latitude: 60.17
  readonly property real longitude: 24.94

  property int temperature: 0
  property bool ready: false
  property string icon: "cloud_off"

  function iconFor(code, isDay) {
    if (code <= 1) return isDay ? "clear_day" : "clear_night";
    if (code === 2)
      return isDay ? "partly_cloudy_day" : "partly_cloudy_night";
    if (code === 3) return "cloud";
    if (code === 45 || code === 48) return "foggy";
    if ([56, 57, 66, 67].includes(code)) return "rainy_snow"; // freezing
    if ([51, 53, 55, 61].includes(code)) return "rainy_light";
    if (code === 63 || code === 80 || code === 81) return "rainy";
    if (code === 65 || code === 82) return "rainy_heavy";
    if ([71, 73, 77, 85].includes(code)) return "weather_snowy";
    if (code === 75 || code === 86) return "snowing_heavy";
    if (code >= 95) return "thunderstorm";
    return "cloud_off";
  }

  function refresh() {
    const xhr = new XMLHttpRequest();
    xhr.onreadystatechange = () => {
      if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200) return;
      const current = JSON.parse(xhr.responseText).current;
      root.temperature = Math.round(current.temperature_2m);
      root.icon = root.iconFor(current.weather_code, current.is_day === 1);
      root.ready = true;
    };
    xhr.open(
      "GET",
      "https://api.open-meteo.com/v1/forecast" +
        `?latitude=${latitude}&longitude=${longitude}` +
        "&current=temperature_2m,weather_code,is_day"
    );
    xhr.send();
  }

  Timer {
    // retry every 30 s until first success, then every 15 min
    interval: root.ready ? 900000 : 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }
}