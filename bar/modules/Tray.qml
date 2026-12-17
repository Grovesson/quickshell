import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs

RowLayout {
    spacing: 4
    visible: trayItems.count > 0

    Repeater {
        id: trayItems
        model: SystemTray.items

        delegate: MouseArea {
            id: button

            required property SystemTrayItem modelData

            implicitWidth: Theme.fontSize + 4
            implicitHeight: 24
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            IconImage {
                anchors.centerIn: parent
                width: Theme.fontSize
                height: width
                source: button.modelData.icon
            }

            QsMenuAnchor {
                id: trayMenu

                menu: button.modelData.menu

                anchor {
                    window: button.QsWindow.window
                    item: button
                    edges: Edges.Bottom
                    gravity: Edges.Bottom
                }
            }

            onClicked: mouse => {
                const item = button.modelData;
                if (mouse.button === Qt.RightButton || item.onlyMenu) {
                    if (item.hasMenu)
                        trayMenu.open();
                } else {
                    item.activate();
                }
            }
        }
    }
}
