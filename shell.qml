import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

ShellRoot {
    id: root
    GpuInfo {
        id: gpuInfo
    }
    CpuInfo {
        id: cpuInfo
    }
    Theme {
        id: theme
    }
    SystemInfo {
        id: systemInfo
    }
    Weather {
        id: weatherInfo
    }
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // When bar sleeps (in seconds)
    IdleMonitor {
        id: idleMonitor
        timeout: 180
        respectInhibitors: false
    }
    Variants {
        model: Quickshell.screens

        PanelWindow {
            property var modelData
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 30
            color: theme.background

            Rectangle {
                anchors.fill: parent
                color: "transparent"
                property bool idle
                idle: idleMonitor.isIdle
                opacity: idle ? 0.25 : 1.0
                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }

                Workspaces {
                    id: leftGroup
                    barTheme: theme
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                }

                ActiveWindowTitle {
                    barTheme: theme
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, Math.max(0, parent.width - Math.max(leftGroup.width, rightGroup.width) * 2 - 32))
                }

                RowLayout {
                    id: rightGroup
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Text {
                        text: `CPU:${cpuInfo.utilization}%/${cpuInfo.temperature}°C`
                        color: cpuInfo.temperature > 80 ? theme.danger : cpuInfo.temperature > 60 ? theme.warning : theme.text
                        font.pixelSize: theme.fontSize
                        font.family: theme.fontFamily
                    }
                    Text {
                        text: `GPU:${gpuInfo.utilization}%/${gpuInfo.temperature}°C`
                        color: gpuInfo.temperature > 80 ? theme.danger : gpuInfo.temperature > 60 ? theme.warning : theme.text
                        font.pixelSize: theme.fontSize
                        font.family: theme.fontFamily
                    }
                    Text {
                        text: `Mem:${systemInfo.memUtil}%`
                        color: systemInfo.memUtil > 80 ? theme.danger : systemInfo.memUtil > 60 ? theme.warning : theme.text
                        font.pixelSize: theme.fontSize
                        font.family: theme.fontFamily
                    }
                    Text {
                        text: `Disk:${systemInfo.diskUtil}%`
                        color: systemInfo.diskUtil > 80 ? theme.danger : systemInfo.diskUtil > 60 ? theme.warning : theme.text
                        font.pixelSize: theme.fontSize
                        font.family: theme.fontFamily
                    }
                    Text {
                        text: weatherInfo.weatherText
                        color: theme.temperatureColor(weatherInfo.temperature)
                        font.pixelSize: theme.fontSize
                        font.family: theme.fontFamily
                    }
                    Text {
                        id: clockText
                        text: Qt.formatDateTime(clock.date, "dd.MM. hh:mm")
                        color: theme.text
                        font.pixelSize: theme.fontSize
                        font.family: theme.fontFamily
                    }
                }
            }
        }
    }
}
