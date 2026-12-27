import QtQuick
import Quickshell
import qs.theme

Item {
    id: appRow

    required property var modelData

    readonly property bool selected: ListView.isCurrentItem
    readonly property string iconPath: Quickshell.iconPath(
        modelData.icon,
        "application-x-executable"
    )

    height: 48

    Rectangle {
        anchors.fill: parent
        visible: appRow.selected
        color: Theme.backgroundAccent
        radius: parent.height / 2
    }

    Image {
        id: appIcon
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        source: appRow.iconPath
        asynchronous: true
        width: 32
        height: width
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: appIcon.right
        anchors.right: parent.right
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        Text {
            id: appName

            width: parent.width
            text: appRow.modelData.name
            elide: Text.ElideRight
            color: Theme.text

            font {
                family: Theme.fontFamilyDisplay
                pixelSize: 18
                weight: Theme.fontMedium
            }
        }

        Text {
            width: parent.width
            text: appRow.modelData.comment || appRow.modelData.name
            elide: Text.ElideRight
            color: Theme.textSecondary
            font {
                family: Theme.fontFamily
                pixelSize: 14
            }
        }
    }
}