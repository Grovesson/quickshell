import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.modules.bar.barComponents

Scope {
    IdleMonitor {
        id: idleMonitor
        timeout: 15 // Seconds
        respectInhibitors: false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            implicitHeight: Theme.barHeight
            color: Theme.background
            anchors {
                top: true
                left: true
                right: true
            }
            Item {
                id: bar
                anchors.fill: parent
                opacity: idleMonitor.isIdle ? 0.25 : 1
                anchors.leftMargin: 8
                anchors.rightMargin: 8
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
                    // ActiveWindowTitle {}
                }

                RowLayout {
                    id: middleModules
                    anchors.centerIn: parent
                    spacing: 8
                    Clock {}
                    Weather {}
                }

                RowLayout {
                    id: rightModules
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    CPU {}
                    GPU {}
                    Memory {}
                    Disk {}
                    VPN {}
                    Tray {}
                }
            }
        }
    }
}
