pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool enabled: false

    function toggle() {
        enabled = !enabled;
    }

    property Process _inhibitProc: Process {
        running: root.enabled || ShellState.isLocked
        command: [
            "systemd-inhibit",
            "--what=idle:sleep",
            "--who=Cherry Shell",
            "--why=Coffee Mode / Locked",
            "sleep",
            "infinity"
        ]
    }
}

