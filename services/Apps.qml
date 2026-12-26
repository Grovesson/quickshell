pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property var allApps: {
        let apps = DesktopEntries.applications.values.slice()
        apps.sort((a, b) => a.name.localeCompare(b.name))
        return apps
    }

    function search(query) {
        return allApps.filter(app => (app.name + " " + app.comment).toLowerCase().includes(query.toLowerCase()))
    }
}