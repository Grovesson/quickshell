import QtQuick
import qs.components
import qs.services
import qs.theme

Row {
  id: root

  spacing: 4

  Icon {
    anchors.verticalCenter: parent.verticalCenter
    icon: WeatherData.icon
    iconSize: Theme.fontSize * 4/3
    opticalSize: 128
  }

  Text {
    anchors.verticalCenter: parent.verticalCenter
    text: WeatherData.ready ? `${WeatherData.temperature}°` : "--"
    color: Theme.text
    font {
        pixelSize: Theme.fontSize
    }
  }

  // click to refresh
  TapHandler {
    onTapped: WeatherData.refresh()
  }
}