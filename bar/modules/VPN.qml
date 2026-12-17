import QtQuick
import Quickshell.Io
import qs

Text {
    id: root

    property bool vpnActive: false

    text: "VPN"
    color: Theme.accent
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
    opacity: vpnActive ? 1 : 0.25

    Process {
        id: checkVpn

        command: ["nmcli", "-g", "NAME", "connection", "show", "--active"]

        stdout: StdioCollector {
            id: output

            onStreamFinished: {
                root.vpnActive = output.text.split("\n").includes("airvpn_eu");
            }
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
