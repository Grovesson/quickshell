import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs

Item {
    id: root

    implicitHeight: 30
    implicitWidth: 16
    visible: trayItems.count > 0

    onVisibleChanged: {
        if (!visible)
            trayPopup.visible = false;
    }

    property real progress: trayPopup.visible ? 1 : 0

    Behavior on progress {
        NumberAnimation {
            duration: 200
            easing.type: Easing.InOutCubic
        }
    }

    MouseArea {
        id: toggle

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: trayPopup.visible = !trayPopup.visible

        Shape {
            id: chevron
            readonly property real tipOffset: height * 0.125 * (1 - 2 * root.progress)
            anchors.centerIn: parent
            height: Theme.fontSize
            width: height
            antialiasing: true

            ShapePath {
                strokeColor: Theme.accent
                strokeWidth: 2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                startX: chevron.width * 0.25
                startY: chevron.height / 2 - chevron.tipOffset

                PathLine {
                    x: chevron.width * 0.5
                    y: chevron.height / 2 + chevron.tipOffset
                }

                PathLine {
                    x: chevron.width * 0.75
                    y: chevron.height / 2 - chevron.tipOffset
                }
            }
        }
    }

    PopupWindow {
        id: trayPopup

        readonly property int padding: 8

        visible: false
        color: "transparent"
        implicitWidth: icons.implicitWidth + padding * 2
        implicitHeight: icons.implicitHeight + padding * 2

        anchor {
            item: toggle
            edges: Edges.Right | Edges.Bottom
            gravity: Edges.Left | Edges.Bottom
            adjustment: PopupAdjustment.SlideX
        }

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: Theme.background
            border.color: Theme.backgroundAccent
            border.width: 1

            focus: true
            Keys.onEscapePressed: trayPopup.visible = false

            Grid {
                id: icons

                anchors.centerIn: parent
                columns: Math.max(1, Math.min(5, trayItems.count))
                spacing: 4

                Repeater {
                    id: trayItems
                    model: SystemTray.items

                    delegate: MouseArea {
                        id: button

                        required property SystemTrayItem modelData

                        width: Math.max(30, Theme.fontSize + 14)
                        height: width
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: button.containsMouse ? Theme.backgroundAccent : "transparent"
                        }

                        IconImage {
                            anchors.centerIn: parent
                            width: Math.max(16, Theme.fontSize)
                            height: width
                            source: button.modelData.icon
                        }

                        QsMenuAnchor {
                            id: trayMenu

                            menu: button.modelData.menu
                            anchor {
                                item: button
                                edges: root.bottomBar ? Edges.Top : Edges.Bottom
                            }
                        }

                        onClicked: mouse => {
                            const item = button.modelData;
                            if (mouse.button === Qt.RightButton || item.onlyMenu) {
                                if (item.hasMenu)
                                    trayMenu.open();
                            } else {
                                item.activate();
                                trayPopup.visible = false;
                            }
                        }
                    }
                }
            }
        }
    }
}
