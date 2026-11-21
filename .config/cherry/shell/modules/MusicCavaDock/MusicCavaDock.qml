import QtQuick
import Quickshell
import qs.core
import qs.services

Item {
    id: root

    anchors.fill: parent

    property bool hasFullscreen: false
    readonly property real uiScale: Theme.scaleFor(QsWindow.window?.screen)
    readonly property bool shown: MediaService.isPlaying && !hasFullscreen && !ShellState.controlCenterOpened && !ShellState.powerMenuOpened
    readonly property Item panelItem: shown ? dockPanel : null

    Item {
        id: dockPanel

        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: Theme.scaledBarHeight(QsWindow.window?.screen)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.screenBorderSize

        width: Theme.radius + Theme.screenBorderSize + (28 * root.uiScale)

        visible: root.shown || opacity > 0
        opacity: root.shown ? 1 : 0
        transform: Translate {
            x: root.shown ? 0 : dockPanel.width
            Behavior on x {
                NumberAnimation {
                    duration: 240
                    easing.type: Easing.OutCubic
                }
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        SidePanelShape {
            anchors.fill: parent
            edge: Qt.RightEdge
            invRadius: Theme.radius
            bgColor: Theme.background
            borderColor: Theme.borderColor
        }

        Canvas {
            id: cavaCanvas
            anchors.fill: parent
            anchors.topMargin: Theme.radius + (4 * root.uiScale)
            anchors.bottomMargin: Theme.radius + (4 * root.uiScale)
            anchors.leftMargin: Theme.radius + (4 * root.uiScale)
            anchors.rightMargin: Theme.screenBorderSize + (2 * root.uiScale)

            renderTarget: Canvas.FramebufferObject
            renderStrategy: Canvas.Threaded

            property var _smoothed: []

            Connections {
                target: AudioVisualizer
                function onBarsChanged() {
                    if (root.shown)
                        cavaCanvas.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();

                const bars = AudioVisualizer.bars;
                const w = width;
                const h = height;
                if (w <= 0 || h <= 0)
                    return;

                const count = Math.max(24, Math.floor(h / (7 * root.uiScale)));
                if (_smoothed.length !== count)
                    _smoothed = new Array(count).fill(0);

                const gap = 3 * root.uiScale;
                const barH = Math.max(2, (h - gap * (count - 1)) / count);
                const rawMax = 500;

                for (let i = 0; i < count; i++) {
                    let raw = 0;
                    if (bars && bars.length > 0) {
                        const pos = (i / (count - 1)) * (bars.length - 1);
                        const i0 = Math.floor(pos);
                        const i1 = Math.min(bars.length - 1, i0 + 1);
                        const frac = pos - i0;
                        raw = (bars[i0] ?? 0) * (1 - frac) + (bars[i1] ?? 0) * frac;
                    }

                    const norm = Math.min(1.0, Math.max(0.05, raw / rawMax));
                    _smoothed[i] = _smoothed[i] * 0.45 + norm * 0.55;

                    const barW = Math.max(3 * root.uiScale, _smoothed[i] * w);
                    const y = h - (i + 1) * barH - i * gap;
                    const x = w - barW;

                    const grad = ctx.createLinearGradient(x, y, w, y);
                    grad.addColorStop(0, Theme.color6.toString());
                    grad.addColorStop(1, Theme.selected.toString());

                    ctx.fillStyle = grad;
                    ctx.beginPath();
                    ctx.roundedRect(x, y, barW, barH, barH / 2, barH / 2);
                    ctx.fill();
                }
            }
        }

        HoverHandler {
            cursorShape: Qt.PointingHandCursor
        }
        TapHandler {
            onTapped: MediaService.togglePlayPause()
        }
    }
}
