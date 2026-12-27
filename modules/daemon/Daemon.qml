import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.theme

Scope {
    NotificationServer {
        id: server

        imageSupported: true
        onNotification: notification => notification.tracked = true
    }

    PanelWindow {
        anchors {
            top: true
            right: true
        }
        margins {
            top: 12
            right: 12
        }

        implicitWidth: 400
        implicitHeight: Math.max(1, list.implicitHeight)
        color: "transparent"
        visible: server.trackedNotifications.values.length > 0

        Column {
            id: list

            width: parent.width
            spacing: 8

            Repeater {
                model: server.trackedNotifications

                Rectangle {
                    id: card

                    required property Notification modelData

                    readonly property string picture: {
                        if (modelData.image !== "")
                            return modelData.image;

                        const icon = modelData.appIcon;
                        if (icon.startsWith("/"))
                            return "file://" + icon;
                        if (icon.startsWith("file:") || icon.startsWith("image:"))
                            return icon;
                        return Quickshell.iconPath(icon, true);
                    }

                    width: list.width
                    implicitHeight: row.implicitHeight + 24
                    radius: 8
                    color: Theme.background
                    border {
                        color: Theme.backgroundAccent
                        width: 1
                    }

                    // Click to dismiss
                    MouseArea {
                        anchors.fill: parent
                        onClicked: card.modelData.dismiss()
                    }

                    // 0 = never expire, -1 = use our default
                    Timer {
                        running: card.modelData.expireTimeout !== 0
                            && card.modelData.urgency !== NotificationUrgency.Critical
                        interval: card.modelData.expireTimeout > 0
                            ? card.modelData.expireTimeout
                            : 5000
                        onTriggered: card.modelData.expire()
                    }

                    RowLayout {
                        id: row

                        anchors {
                            fill: parent
                            margins: 12
                        }
                        spacing: 12

                        Image {
                            Layout.preferredWidth: 96
                            Layout.preferredHeight: 96
                            Layout.alignment: Qt.AlignTop
                            visible: card.picture !== ""
                            source: card.picture
                            sourceSize: Qt.size(96, 96)
                            fillMode: Image.PreserveAspectFit
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop

                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.appName
                                textFormat: Text.PlainText
                                color: Theme.text
                                elide: Text.ElideRight
                                font {
                                    family: fontFamilyDisplay
                                    pixelSize: Theme.fontSize
                                    weight: Theme.fontMedium
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: card.modelData.body
                                textFormat: Text.PlainText
                                color: Theme.textSecondary
                                wrapMode: Text.Wrap
                                maximumLineCount: 4
                                elide: Text.ElideRight
                                font {
                                    pixelSize: 14
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}