import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import QtQuick
import qs

Scope {
    NotificationServer {
        id: server

        bodySupported: true
        keepOnReload: false
        onNotification: notification => notification.tracked = true
    }

    component CardText: Text {
        width: parent.width
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        elide: Text.ElideRight
    }

    PanelWindow {
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0] ?? null

        anchors.top: true
        anchors.right: true
        margins.top: 8
        margins.right: 8
        exclusiveZone: 0
        focusable: false

        implicitWidth: 360
        implicitHeight: Math.max(1, cards.implicitHeight)
        color: "transparent"
        visible: notifications.count > 0

        Column {
            id: cards

            width: parent.width
            spacing: 8

            Repeater {
                id: notifications

                model: server.trackedNotifications

                delegate: Rectangle {
                    id: card

                    required property Notification modelData
                    readonly property real timeout: modelData.expireTimeout

                    width: cards.width
                    height: content.implicitHeight + 24
                    radius: 6
                    color: Theme.background
                    border.color: Theme.accent

                    Column {
                        id: content

                        x: 12
                        y: 12
                        width: parent.width - 24
                        spacing: 4

                        CardText {
                            text: card.modelData.appName
                            visible: text.length > 0
                            maximumLineCount: 1
                            color: Theme.accent
                            font.pixelSize: Theme.fontSize - 3
                        }

                        CardText {
                            text: card.modelData.summary
                            maximumLineCount: 2
                            font.bold: true
                        }

                        CardText {
                            text: card.modelData.body
                            visible: text.length > 0
                            maximumLineCount: 4
                        }
                    }

                    HoverHandler {
                        id: hover

                        cursorShape: Qt.PointingHandCursor
                    }

                    TapHandler {
                        onTapped: card.modelData.dismiss()
                    }

                    Timer {
                        interval: card.timeout > 0 ? Math.round(card.timeout * 1000) : 5000
                        running: card.timeout !== 0 && !hover.hovered
                        onTriggered: card.modelData.expire()
                    }
                }
            }
        }
    }
}
