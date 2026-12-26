pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property bool launcher: false
    property bool tray: false

    function closeAll() {
        root.launcher = false
        root.tray = false
    }

    function toggleLauncher() {
        const opening = !root.launcher
        root.closeAll()
        root.launcher = opening
    }

    function toggleTray() {
        const opening = !root.tray
        root.closeAll()
        root.tray = opening
    }
}