import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.theme
import qs.components

PanelWindow {
    id: launcher

    readonly property bool shown: Popups.launcher
    readonly property var apps: Apps.search(searchField.text)
    property int selectedIndex: 0

    onAppsChanged: selectedIndex = 0

    function activateSelected() {
        if (!resultsContainer.resultsShown)
            return

        const app = apps[selectedIndex]
        if (!app)
            return

        app.execute()
        Popups.closeAll()
    }

    function moveSelection(delta) {
        if (!resultsContainer.resultsShown || apps.length === 0)
            return

        selectedIndex = Math.max(
            0,
            Math.min(selectedIndex + delta, apps.length - 1)
        )
    }

    anchors {
        top: true
        right: true
        bottom: true
        left: true
    }

    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: shown
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    Region {
        id: nothing
    }

    mask: shown ? null : nothing

    MouseArea {
        anchors.fill: parent
        onPressed: Popups.closeAll()
    }

    Rectangle {
        id: searchBar

        y: Math.round(parent.height * 1 / 3)
        anchors.horizontalCenter: parent.horizontalCenter

        width: parent.width / (searchField.text === "" ? 5 : 4)
        height: 64
        radius: height / 2

        color: Theme.background
        border.color: Theme.backgroundAccent
        border.width: 1

        opacity: launcher.shown ? 1 : 0
        scale: launcher.shown ? 1 : 1.1

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic

                onRunningChanged: {
                    if (!running && !launcher.shown)
                        searchField.clear()
                }
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Behavior on width {
            SpringAnimation {
                spring: 7
                damping: 0.45
                mass: 1
            }
        }

        Icon {
            id: searchIcon
            x: parent.radius / 2
            anchors.verticalCenter: parent.verticalCenter
            icon: "search"
            color: Theme.text
            font {
                pixelSize: Theme.iconSize * 1.5
            }
        }

        TextInput {
            id: searchField
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: searchIcon.right
            anchors.right: parent.right
            anchors.leftMargin: 8
            anchors.rightMargin: 16
            focus: true
            clip: true
            color: Theme.text

            font {
                family: Theme.fontFamilyDisplay
                pixelSize: Theme.fontSize * 1.5
                weight: 300
            }

            Keys.onEscapePressed: Popups.closeAll()
            Keys.onUpPressed: launcher.moveSelection(-1)
            Keys.onDownPressed: launcher.moveSelection(1)
            Keys.onReturnPressed: launcher.activateSelected()
            Keys.onEnterPressed: launcher.activateSelected()

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: searchField.text === ""
                text: "Search..."
                color: Theme.text
                font: searchField.font
                opacity: 1 / 3
            }
        }
    }

    Rectangle {
        id: resultsContainer

        readonly property bool resultsShown:
            launcher.shown && searchField.text !== ""

        anchors.horizontalCenter: parent.horizontalCenter

        y: searchBar.y + searchBar.height * (resultsShown ? 1 : 2)
        width: searchBar.width
        height: Math.round(parent.height * 1 / 3) - searchBar.height
        radius: searchBar.radius

        color: Theme.background
        border.color: Theme.backgroundAccent
        border.width: searchBar.border.width

        opacity: resultsShown ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        Behavior on y {
            SpringAnimation {
                spring: 7
                damping: 0.45
                mass: 1
            }
        }

        ListView {
            id: listView
            anchors.fill: parent
            anchors.leftMargin: Theme.fontSize
            anchors.rightMargin: Theme.fontSize
            anchors.topMargin: Theme.fontSize
            anchors.bottomMargin: Theme.fontSize

            clip: true
            spacing: 8
            boundsBehavior: Flickable.StopAtBounds

            model: launcher.apps
            currentIndex: count > 0 ? launcher.selectedIndex : -1

            delegate: AppRow {
                width: listView.width
            }
        }
    }
}