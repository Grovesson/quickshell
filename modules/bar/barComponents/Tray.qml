import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import Quickshell.Hyprland
import qs.theme

Item {
    id: tray

    implicitHeight: Theme.fontSize * 2
    implicitWidth: chevron.width
    visible: trayItems.count > 0

    onVisibleChanged: {
        if (!visible)
            trayPopup.visible = false;
    }

    property real progress: trayPopup.visible ? 1 : 0

    Behavior on progress {
        NumberAnimation {
            duration: 67
            easing.type: Easing.Linear
        }
    }

    MouseArea {
        id: toggle
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            trayPopup.visible = !trayPopup.visible;
        }

        Shape {
            id: chevron
            readonly property real tipOffset: height * 0.125 * (1 - 2 * tray.progress)
            anchors.centerIn: parent
            height: Theme.fontSize
            width: height
            antialiasing: true

            ShapePath {
                strokeColor: Theme.text
                strokeWidth: 1.6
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

    HyprlandFocusGrab {
        windows: [trayPopup]
        active: trayPopup.visible

        onCleared: trayPopup.visible = false
    }

    PopupWindow {
        id: trayPopup

        readonly property int padding: 8

        visible: false
        color: "transparent"
        implicitWidth: icons.implicitWidth + 2 * padding
        implicitHeight: icons.implicitHeight + 2 * padding

        anchor {
            item: toggle
            edges: Edges.Bottom | Edges.Right
            gravity: Edges.Bottom | Edges.Left
            adjustment: PopupAdjustment.SlideX
        }

        Rectangle {
            anchors.fill: parent
            radius: 10
            topRightRadius: 0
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
                                edges: Edges.Bottom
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
