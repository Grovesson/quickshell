//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import qs.modules.daemon
import qs.modules.wallpaper
import qs.modules.launcher
import qs.modules.bar
import qs.services

ShellRoot {
    Bar {}
    Daemon {}
    Launcher {}

    IpcHandler {
        target: "launcher"

        function toggle():void {
            Popups.toggleLauncher()
        }
    }
}
