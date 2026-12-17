import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs
import qs.bar.modules

Scope {
    IdleMonitor {
        id: idleMonitor
        timeout: 180
        respectInhibitors: false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            screen: modelData
            implicitHeight: 30
            color: Theme.background

            anchors {
                top: true
                left: true
                right: true
            }

            Item {
                anchors.fill: parent
                opacity: idleMonitor.isIdle ? 0.25 : 1

                Behavior on opacity {
                    NumberAnimation {
                        duration: 200
                    }
                }

                RowLayout {
                    id: leftModules

                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Workspaces {}
                }

                RowLayout {
                    id: middleModules
                    readonly property real sideWidth: Math.max(leftModules.width, rightModules.width)

                    anchors.centerIn: parent
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, parent.width - 2 * sideWidth - 32)
                    clip: true

                    ActiveWindowTitle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                    }
                }

                RowLayout {
                    id: rightModules

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Tray {}
                    VPN {}
                    CPU {}
                    GPU {}
                    System {}
                    Weather {}
                    Date {}
                    Clock {}
                }
            }
        }
    }
}
