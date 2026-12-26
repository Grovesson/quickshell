import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications as Notifications
import qs.theme
import qs.services as Services

Scope {
    Services.NotificationServer {
        id: server
    }

    component CardText: Text {
        width: parent.width
        visible: text.length > 0
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        elide: Text.ElideRight
    }

    PanelWindow {
        screen: Quickshell.screens.find(
            s => s.name === Hyprland.focusedMonitor?.name
        ) ?? Quickshell.screens[0] ?? null

        anchors.top: true
        anchors.right: true
        margins.top: 8
        margins.right: 8
        exclusiveZone: 0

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

                    required property Notifications.Notification modelData

                    readonly property int timeoutMs: modelData.expireTimeout
                    readonly property bool critical:
                        modelData.urgency === Notifications.NotificationUrgency.Critical

                    width: cards.width
                    height: content.implicitHeight + 24
                    radius: 6
                    color: hover.hovered ? Theme.backgroundAccent : Theme.background
                    border.color: critical ? Theme.warning : Theme.accent

                    NumberAnimation on opacity {
                        from: 0
                        to: 1
                        duration: 150
                        easing.type: Easing.OutCubic
                    }

                    Row {
                        id: content

                        x: 12
                        y: 12
                        width: parent.width - 24
                        spacing: 12

                        Image {
                            id: preview

                            readonly property bool hasImage: source.toString() !== ""

                            width: 72
                            height: 72
                            source: card.modelData.image
                            asynchronous: true
                            fillMode: Image.PreserveAspectFit
                            visible: hasImage
                            opacity: status === Image.Ready ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        Column {
                            width: content.width - (preview.hasImage
                                ? preview.width + content.spacing
                                : 0)
                            spacing: 4

                            Item {
                                id: appHeader

                                width: parent.width
                                height: Math.max(
                                    appIcon.visible ? appIcon.height : 0,
                                    appName.visible ? appName.implicitHeight : 0
                                )

                                Image {
                                    id: appIcon

                                    width: 14
                                    height: 14
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    fillMode: Image.PreserveAspectFit
                                    visible: source.toString() !== ""
                                        && status !== Image.Error

                                    source: {
                                        const icon = card.modelData.appIcon;
                                        if (!icon)
                                            return "";
                                        if (icon.startsWith("file:"))
                                            return icon;
                                        if (icon.startsWith("/"))
                                            return "file://" + icon;
                                        return Quickshell.iconPath(icon, true);
                                    }
                                }

                                CardText {
                                    id: appName

                                    x: appIcon.visible ? appIcon.width + 6 : 0
                                    width: appHeader.width - x
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: card.modelData.appName
                                    maximumLineCount: 1
                                    color: Theme.accent
                                    font.pixelSize: Theme.fontSize - 3
                                }
                            }

                            CardText {
                                text: card.modelData.summary
                                maximumLineCount: 2
                                font.bold: true
                            }

                            CardText {
                                text: card.modelData.body
                                maximumLineCount: 4
                            }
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
                        interval: card.timeoutMs > 0 ? card.timeoutMs : 5000
                        running: card.timeoutMs !== 0 && !hover.hovered
                        onTriggered: card.modelData.expire()
                    }
                }
            }
        }
    }
}