pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import qs.core

Singleton {
    id: root

    readonly property string wallpaperPath: _adapter.wallpaperPath
    readonly property string thumbnailPath: _adapter.thumbnailPath
    readonly property bool hasCustomWallpaper: wallpaperPath !== ""
    readonly property string effectiveWallpaper: hasCustomWallpaper
        ? (wallpaperPath.startsWith("file://") ? wallpaperPath : "file://" + wallpaperPath)
        : Theme.wallpaper
    readonly property bool isLiveWallpaper: /\.(mp4|mkv|webm|mov|avi)$/i.test(effectiveWallpaper)
    readonly property string previewImage: (hasCustomWallpaper && thumbnailPath !== "")
        ? (thumbnailPath.startsWith("file://") ? thumbnailPath : "file://" + thumbnailPath)
        : effectiveWallpaper

    property Process _mkdirProc: Process {
        command: ["mkdir", "-p", Quickshell.env("HOME") + "/.cache/cherry"]
        running: true
    }

    property FileView _fileView: FileView {
        path: Quickshell.env("HOME") + "/.cache/cherry/lockscreen.json"
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: _adapter
            property string wallpaperPath: ""
            property string thumbnailPath: ""
        }
    }

    function setWallpaper(path, thumbnail) {
        _adapter.wallpaperPath = path;
        _adapter.thumbnailPath = thumbnail ?? "";
        _fileView.writeAdapter();
    }

    function resetToDesktop() {
        _adapter.wallpaperPath = "";
        _adapter.thumbnailPath = "";
        _fileView.writeAdapter();
    }
}
