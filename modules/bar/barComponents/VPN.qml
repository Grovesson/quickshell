import QtQuick
import Quickshell.Io
import qs.theme
import qs.assets

Item {
    id: vpn

    property bool vpnActive: false

    visible: vpnActive
    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    function toggle(): void {
        if (!toggleVpn.running)
            toggleVpn.running = true;
    }

    IpcHandler {
        target: "vpn"

        function toggle(): void {
            vpn.toggle();
        }
    }

    VpnIcon {
        id: icon
        color: Theme.accent
        iconHeight: Theme.fontSize / 1.25
        strokeWidth: 1.6
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: vpn.toggle()
    }

    Process {
        id: checkVpn
        command: ["nmcli", "-g", "NAME", "connection", "show", "--active"]

        stdout: StdioCollector {
            onStreamFinished: {
                vpn.vpnActive = text.split("\n").includes("airvpn_eu");
            }
        }
    }

    Process {
        id: toggleVpn
        command: ["sh", "-c", "nmcli -t -f NAME connection show --active " + "| grep -qx airvpn_eu " + "&& nmcli connection down airvpn_eu " + "|| nmcli connection up airvpn_eu"]

        onExited: {
            if (!checkVpn.running)
                checkVpn.running = true;
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true

        onTriggered: {
            if (!checkVpn.running)
                checkVpn.running = true;
        }
    }
}
