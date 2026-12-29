pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool isStarting: false
    property bool isSearching: false
    property string currentQuery: ""
    property string statusText: ""
    property var suggestions: []
    property string _pendingSearchQuery: ""

    property Timer _clearStartingTimer: Timer {
        interval: 4000
        onTriggered: {
            root.isStarting = false;
            if (root.statusText === "Fetching stream...")
                root.statusText = "";
        }
    }

    property Timer _searchDebounce: Timer {
        interval: 350
        onTriggered: root._runSearch(root._pendingSearchQuery)
    }

    property Process _searchProc: Process {
        id: searchProc
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                root.isSearching = false;
                const lines = text.trim().split("\n");
                const results = [];
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim();
                    if (line === "")
                        continue;
                    const parts = line.split("\t");
                    if (parts.length < 4)
                        continue;
                    results.push({
                        title: parts[0],
                        channel: parts[1] || "YouTube",
                        duration: parts[2] === "NA" ? "LIVE" : (parts[2] || ""),
                        url: parts[3]
                    });
                }
                root.suggestions = results;
            }
        }

        onExited: {
            root.isSearching = false;
        }
    }

    property Process _playProc: Process {
        id: playProc
        running: false
        onStarted: {
            root.isStarting = false;
            root.statusText = "";
        }
        onExited: code => {
            root.isStarting = false;
            root.statusText = "";
            if (code !== 0)
                console.warn("OnlineMusicService mpv exited with code:", code);
        }
    }

    function requestSuggestions(query) {
        const q = (query || "").trim();
        if (q.length < 2) {
            _searchDebounce.stop();
            if (_searchProc.running)
                _searchProc.running = false;
            root.isSearching = false;
            root.suggestions = [];
            return;
        }
        root._pendingSearchQuery = q;
        _searchDebounce.restart();
    }

    function _runSearch(q) {
        if (q.length < 2)
            return;
        if (_searchProc.running)
            _searchProc.running = false;
        root.isSearching = true;
        _searchProc.command = [
            "yt-dlp",
            "--flat-playlist",
            "--no-warnings",
            "--print", "%(title)s\t%(channel)s\t%(duration_string)s\t%(url)s",
            `ytsearch6:${q}`
        ];
        _searchProc.running = true;
    }

    function clearSuggestions() {
        _searchDebounce.stop();
        root.suggestions = [];
    }

    function playUrl(url, title) {
        if (!url)
            return;
        root.suggestions = [];
        root.currentQuery = title || url;
        root.isStarting = true;
        root.statusText = "Fetching stream...";
        _clearStartingTimer.restart();

        if (_playProc.running)
            _playProc.running = false;

        _playProc.command = [
            "mpv",
            "--no-video",
            "--force-window=no",
            "--ytdl-format=bestaudio/best",
            "--stream-lavf-o=reconnect=1,reconnect_streamed=1,reconnect_delay_max=5",
            "--script-opts=mpris-name=cherry-online-music",
            url,
            `ytdl://ytsearch10:${title || "music mix"}`
        ];
        _playProc.running = true;
    }

    function playQuery(query) {
        const q = (query || "").trim();
        if (q === "")
            return;

        root.suggestions = [];
        root.currentQuery = q;
        root.isStarting = true;
        root.statusText = "Fetching stream...";
        _clearStartingTimer.restart();

        if (_playProc.running)
            _playProc.running = false;

        _playProc.command = [
            "mpv",
            "--no-video",
            "--force-window=no",
            "--ytdl-format=bestaudio/best",
            "--stream-lavf-o=reconnect=1,reconnect_streamed=1,reconnect_delay_max=5",
            "--script-opts=mpris-name=cherry-online-music",
            `ytdl://ytsearch10:${q}`
        ];
        _playProc.running = true;
    }

    function stop() {
        root.isStarting = false;
        root.statusText = "";
        root.suggestions = [];
        if (_playProc.running)
            _playProc.running = false;
    }
}
