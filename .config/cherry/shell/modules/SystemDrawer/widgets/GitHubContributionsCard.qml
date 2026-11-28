import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.services

Item {
    id: root
    property real uiScale: 1.0
    property string username: "tek-sys-hub"

    Layout.fillWidth: true
    implicitHeight: cardCol.implicitHeight

    property int totalContributions: 0
    property var weeks: []
    property bool loading: false
    property string hoveredInfo: ""

    function fetchContributions() {
        if (root.loading)
            return;
        root.loading = true;
        const xhr = new XMLHttpRequest();
        xhr.open("GET", `https://github-contributions-api.jogruber.de/v4/${root.username}?y=last`);
        xhr.timeout = 10000;
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            root.loading = false;
            if (xhr.status !== 200)
                return;
            try {
                const json = JSON.parse(xhr.responseText);
                root.totalContributions = json.total?.lastYear ?? 0;
                const list = json.contributions ?? [];
                if (list.length === 0)
                    return;

                // Group into weeks (Sun=0 .. Sat=6), keep last 26 weeks to fit drawer cleanly
                const allWeeks = [];
                let currentWeek = new Array(7).fill(null);
                for (let i = 0; i < list.length; i++) {
                    const entry = list[i];
                    const d = new Date(entry.date + "T00:00:00");
                    const dow = d.getDay();
                    if (dow === 0 && i > 0) {
                        allWeeks.push(currentWeek);
                        currentWeek = new Array(7).fill(null);
                    }
                    currentWeek[dow] = entry;
                }
                allWeeks.push(currentWeek);

                const maxWeeks = 24;
                root.weeks = allWeeks.length > maxWeeks ? allWeeks.slice(allWeeks.length - maxWeeks) : allWeeks;
                contribCanvas.requestPaint();
            } catch (e) {
                console.error("GitHub contributions parse error:", e);
            }
        };
        xhr.ontimeout = () => { root.loading = false; };
        xhr.onerror = () => { root.loading = false; };
        xhr.send();
    }

    Timer {
        interval: 30 * 60 * 1000
        repeat: true
        running: true
        onTriggered: root.fetchContributions()
    }

    Component.onCompleted: fetchContributions()

    ColumnLayout {
        id: cardCol
        width: parent.width - (30 * root.uiScale)
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8 * root.uiScale

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 8 * root.uiScale

            RowLayout {
                spacing: 6 * root.uiScale
                LucideIcon {
                    icon: "git-branch"
                    size: 16 * root.uiScale
                    color: Theme.selected
                }
                Text {
                    text: root.username
                    font.family: Theme.fontName
                    font.pixelSize: 13 * root.uiScale
                    font.bold: true
                    color: ghLinkHover.hovered ? Theme.selected : Theme.foreground
                }
                HoverHandler {
                    id: ghLinkHover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: Quickshell.execDetached(["xdg-open", `https://github.com/${root.username}`])
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Text {
                text: root.loading && root.weeks.length === 0
                    ? "Loading..."
                    : (root.hoveredInfo !== "" ? root.hoveredInfo : `${root.totalContributions} contributions`)
                font.family: Theme.fontName
                font.pixelSize: 11 * root.uiScale
                color: Theme.foregroundAlt
                opacity: 0.85
            }

            LucideIcon {
                icon: "refresh-cw"
                size: 13 * root.uiScale
                color: refreshHover.hovered ? Theme.selected : Theme.foregroundAlt
                HoverHandler {
                    id: refreshHover
                    cursorShape: Qt.PointingHandCursor
                }
                TapHandler {
                    onTapped: root.fetchContributions()
                }
            }
        }

        // Contribution heatmap grid (full-width edge-to-edge)
        Item {
            id: gridBox
            Layout.fillWidth: true
            readonly property int numWeeks: Math.max(1, root.weeks.length)
            readonly property real gap: 3 * root.uiScale
            readonly property real cellSize: Math.max(6, (width - gap * (numWeeks - 1)) / numWeeks)
            Layout.preferredHeight: (7 * cellSize) + (6 * gap)
            implicitHeight: Layout.preferredHeight

            Canvas {
                id: contribCanvas
                anchors.fill: parent

                readonly property var levelColors: [
                    Qt.rgba(Theme.foreground.r, Theme.foreground.g, Theme.foreground.b, 0.08),
                    Qt.rgba(Theme.color2.r, Theme.color2.g, Theme.color2.b, 0.32),
                    Qt.rgba(Theme.color2.r, Theme.color2.g, Theme.color2.b, 0.55),
                    Qt.rgba(Theme.color2.r, Theme.color2.g, Theme.color2.b, 0.78),
                    Theme.color2
                ]

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                Connections {
                    target: Theme
                    function onColor2Changed() { contribCanvas.requestPaint(); }
                    function onForegroundChanged() { contribCanvas.requestPaint(); }
                }

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const w = width;
                    const h = height;
                    const numWeeks = root.weeks.length;
                    if (w <= 0 || h <= 0 || numWeeks === 0)
                        return;

                    const gap = 3 * root.uiScale;
                    const cellW = (w - gap * (numWeeks - 1)) / numWeeks;
                    const cellH = (h - gap * 6) / 7;
                    const size = Math.max(4, Math.min(cellW, cellH));
                    const totalGridW = numWeeks * size + (numWeeks - 1) * gap;
                    const totalGridH = 7 * size + 6 * gap;
                    const offsetX = (w - totalGridW) / 2;
                    const offsetY = (h - totalGridH) / 2;
                    const r = Math.max(2, size * 0.25);

                    for (let c = 0; c < numWeeks; c++) {
                        const week = root.weeks[c];
                        for (let row = 0; row < 7; row++) {
                            const entry = week[row];
                            const level = entry ? Math.min(4, Math.max(0, entry.level ?? 0)) : 0;
                            const x = offsetX + c * (size + gap);
                            const y = offsetY + row * (size + gap);
                            ctx.fillStyle = levelColors[level].toString();
                            ctx.beginPath();
                            ctx.roundedRect(x, y, size, size, r, r);
                            ctx.fill();
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onExited: root.hoveredInfo = ""
                    onPositionChanged: mouse => {
                        const numWeeks = root.weeks.length;
                        if (numWeeks === 0)
                            return;
                        const gap = 3 * root.uiScale;
                        const cellW = (width - gap * (numWeeks - 1)) / numWeeks;
                        const cellH = (height - gap * 6) / 7;
                        const size = Math.max(4, Math.min(cellW, cellH));
                        const offsetX = (width - (numWeeks * size + (numWeeks - 1) * gap)) / 2;
                        const offsetY = (height - (7 * size + 6 * gap)) / 2;
                        const col = Math.floor((mouse.x - offsetX) / (size + gap));
                        const row = Math.floor((mouse.y - offsetY) / (size + gap));
                        if (col >= 0 && col < numWeeks && row >= 0 && row < 7) {
                            const entry = root.weeks[col][row];
                            if (entry) {
                                root.hoveredInfo = `${entry.date}: ${entry.count}`;
                                return;
                            }
                        }
                        root.hoveredInfo = "";
                    }
                }
            }
        }
    }
}

