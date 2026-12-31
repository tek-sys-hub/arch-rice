import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Qt5Compat.GraphicalEffects
import QtMultimedia
import qs.core
import qs.services

WlSessionLock {
    id: sessionLock
    locked: ShellState.isLocked

    onLockedChanged: {
        const paused = locked ? "True" : "False";
        const py = `import socket, json\n` +
            `try:\n` +
            ` s=socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)\n` +
            ` s.connect('/tmp/cherry-mpvpaper.sock')\n` +
            ` s.sendall((json.dumps({'command':['set_property','pause',${paused}]})+'\\n').encode())\n` +
            ` s.close()\n` +
            `except Exception: pass`;
        Quickshell.execDetached(["python3", "-c", py]);
    }

    WlSessionLockSurface {
        id: surface
        color: "black"

        Connections {
            target: LockerService

            function onUnlocked() {
                ShellState.isLocked = false;
            }

            function onFailed(errorMessage) {
                lockContainer.isAuthenticating = false;
                passwordInput.text = "";
                errorText.text = errorMessage;
                errorText.opacity = 1;
                passwordInput.hasError = true;
                passwordInput.forceActiveFocus();
                errorTimer.restart();
            }
        }

        Timer {
            id: errorTimer
            interval: 2500
            onTriggered: {
                errorText.opacity = 0;
                passwordInput.hasError = false;
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: passwordInput.forceActiveFocus()
        }

        // Wallpaper (static image with blur, or direct hardware-rendered live video) + subtle dark gradient
        Item {
            id: bgSource
            anchors.fill: parent
            visible: LockScreenService.isLiveWallpaper

            Image {
                anchors.fill: parent
                source: LockScreenService.effectiveWallpaper
                fillMode: Image.PreserveAspectCrop
                cache: true
                asynchronous: false
                sourceSize.width: surface.width > 0 ? surface.width : 1920
                sourceSize.height: surface.height > 0 ? surface.height : 1080
                visible: !LockScreenService.isLiveWallpaper
            }

            Loader {
                anchors.fill: parent
                active: LockScreenService.isLiveWallpaper
                sourceComponent: Component {
                    Item {
                        anchors.fill: parent
                        MediaPlayer {
                            id: bgPlayer
                            source: LockScreenService.effectiveWallpaper
                            loops: MediaPlayer.Infinite
                            audioOutput: AudioOutput { muted: true }
                            videoOutput: bgVideo
                            Component.onCompleted: play()
                        }
                        VideoOutput {
                            id: bgVideo
                            anchors.fill: parent
                            fillMode: VideoOutput.PreserveAspectCrop
                        }
                    }
                }
            }
        }

        Loader {
            anchors.fill: parent
            active: !LockScreenService.isLiveWallpaper
            sourceComponent: Component {
                FastBlur {
                    anchors.fill: parent
                    source: bgSource
                    radius: 56
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.55) }
                GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0.36) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.72) }
            }
        }

        Item {
            id: lockContainer
            anchors.fill: parent
            focus: true

            readonly property real uiScale: Theme.scaleFor(surface.screen)
            property bool isAuthenticating: false

            function submitPassword() {
                if (passwordInput.text.length === 0 || lockContainer.isAuthenticating)
                    return;
                lockContainer.isAuthenticating = true;
                errorText.opacity = 0;
                LockerService.authenticate(passwordInput.text);
            }

            Keys.onEscapePressed: {
                passwordInput.text = "";
                errorText.opacity = 0;
                errorTimer.stop();
                passwordInput.hasError = false;
            }

            // ── Top Bar Elements (Weather, Media, Network/Battery, Power) ──
            RowLayout {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 28 * lockContainer.uiScale
                spacing: 8 * lockContainer.uiScale

                LucideIcon {
                    icon: "cloud-sun"
                    size: 18 * lockContainer.uiScale
                    color: Theme.selected
                }
                Text {
                    text: WeatherService.ready
                        ? `${WeatherService.city}  •  ${Math.round(WeatherService.temperature)}°C  ${WeatherService.description}`
                        : WeatherService.city
                    font.family: Theme.fontName
                    font.pixelSize: 14 * lockContainer.uiScale
                    color: "white"
                    opacity: 0.9
                }
            }

            // Top-center Media Controls
            Rectangle {
                visible: MediaService.hasPlayer
                anchors.top: parent.top
                anchors.topMargin: 22 * lockContainer.uiScale
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(340 * lockContainer.uiScale, parent.width * 0.36)
                height: 40 * lockContainer.uiScale
                radius: height / 2
                color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.68)
                border.color: Qt.rgba(1, 1, 1, 0.16)
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14 * lockContainer.uiScale
                    anchors.rightMargin: 14 * lockContainer.uiScale
                    spacing: 10 * lockContainer.uiScale

                    LucideIcon {
                        icon: "music"
                        size: 15 * lockContainer.uiScale
                        color: Theme.selected
                    }
                    Text {
                        Layout.fillWidth: true
                        text: MediaService.artist !== "" ? `${MediaService.title} • ${MediaService.artist}` : MediaService.title
                        font.family: Theme.fontName
                        font.pixelSize: 12 * lockContainer.uiScale
                        color: "white"
                        elide: Text.ElideRight
                    }
                    LucideIcon {
                        icon: "skip-back"
                        size: 14 * lockContainer.uiScale
                        color: "white"
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: MediaService.previous() }
                    }
                    LucideIcon {
                        icon: MediaService.isPlaying ? "pause" : "play"
                        size: 14 * lockContainer.uiScale
                        color: Theme.selected
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: MediaService.togglePlayPause() }
                    }
                    LucideIcon {
                        icon: "skip-forward"
                        size: 14 * lockContainer.uiScale
                        color: "white"
                        HoverHandler { cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: MediaService.next() }
                    }
                }
            }

            // Top-right: Network, Battery & Quick Power Actions
            RowLayout {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 24 * lockContainer.uiScale
                spacing: 16 * lockContainer.uiScale

                RowLayout {
                    spacing: 6 * lockContainer.uiScale
                    LucideIcon {
                        icon: NetworkService.isEthernetConnected
                            ? "network"
                            : Icons.getWifiIcon(NetworkService.wifiEnabled, NetworkService.isWifiConnected, NetworkService.wifi.netStrength)
                        size: 15 * lockContainer.uiScale
                        color: "white"
                    }
                    Text {
                        text: NetworkService.isEthernetConnected
                            ? "Ethernet"
                            : (NetworkService.isWifiConnected ? NetworkService.wifiName : "Offline")
                        font.family: Theme.fontName
                        font.pixelSize: 13 * lockContainer.uiScale
                        color: "white"
                        opacity: 0.85
                    }
                }

                RowLayout {
                    visible: BatteryService.hasBattery
                    spacing: 6 * lockContainer.uiScale
                    LucideIcon {
                        icon: Icons.getBatteryIcon(BatteryService.percentage, BatteryService.isCharging)
                        size: 15 * lockContainer.uiScale
                        color: BatteryService.isCharging ? Theme.color2 : "white"
                    }
                    Text {
                        text: BatteryService.percentage + "%"
                        font.family: Theme.fontName
                        font.pixelSize: 13 * lockContainer.uiScale
                        color: "white"
                        opacity: 0.85
                    }
                }

                RowLayout {
                    spacing: 8 * lockContainer.uiScale
                    CircularActionButton {
                        icon: "rotate-ccw"
                        label: "Restart"
                        diameter: 32
                        iconSize: 14
                        uiScale: lockContainer.uiScale
                        onTapped: PowerService.reboot()
                    }
                    CircularActionButton {
                        icon: "moon"
                        label: "Suspend"
                        diameter: 32
                        iconSize: 14
                        uiScale: lockContainer.uiScale
                        onTapped: PowerService.suspend()
                    }
                    CircularActionButton {
                        icon: "power"
                        label: "Shut Down"
                        diameter: 32
                        iconSize: 14
                        uiScale: lockContainer.uiScale
                        onTapped: PowerService.poweroff()
                    }
                }
            }

            // ── Center: Clean Time + Squircle Avatar + Minimal Capsule Input ──
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 32 * lockContainer.uiScale

                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 6 * lockContainer.uiScale

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6 * lockContainer.uiScale

                        Text {
                            text: Qt.formatDateTime(TimeService.date, "HH")
                            font.family: Theme.fontName
                            font.pixelSize: 118 * lockContainer.uiScale
                            font.bold: true
                            color: "white"
                        }
                        Text {
                            text: ":"
                            font.family: Theme.fontName
                            font.pixelSize: 100 * lockContainer.uiScale
                            font.bold: true
                            color: Theme.selected
                            Layout.bottomMargin: 10 * lockContainer.uiScale
                        }
                        Text {
                            text: Qt.formatDateTime(TimeService.date, "mm")
                            font.family: Theme.fontName
                            font.pixelSize: 118 * lockContainer.uiScale
                            font.bold: true
                            color: Theme.selected
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(TimeService.date, "dddd  •  d MMMM yyyy").toUpperCase()
                        font.family: Theme.fontName
                        font.pixelSize: 14 * lockContainer.uiScale
                        font.letterSpacing: 3.5
                        color: "white"
                        opacity: 0.78
                    }
                }

                // Clean Squircle Avatar + Username + Minimal Frosted Capsule Input
                ColumnLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 14 * lockContainer.uiScale

                    Item {
                        id: avatarBadge
                        width: 78 * lockContainer.uiScale
                        height: 78 * lockContainer.uiScale
                        Layout.alignment: Qt.AlignHCenter

                        readonly property string _avatarSource: AvatarService.hasAvatar ? "file://" + AvatarService.avatarPath : ""

                        Image {
                            id: avatarImage
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: avatarBadge._avatarSource
                            asynchronous: false
                            cache: true
                            visible: false
                            sourceSize.width: width * 2
                            sourceSize.height: height * 2
                        }
                        Rectangle {
                            id: avatarSquircleMask
                            anchors.fill: parent
                            color: "black"
                            radius: 22 * lockContainer.uiScale
                            visible: false
                        }
                        OpacityMask {
                            anchors.fill: parent
                            maskSource: avatarSquircleMask
                            source: avatarImage
                            visible: avatarImage.status === Image.Ready
                        }
                        Rectangle {
                            anchors.fill: parent
                            border.color: Qt.rgba(1, 1, 1, 0.22)
                            border.width: 1
                            color: "transparent"
                            radius: 22 * lockContainer.uiScale
                            visible: avatarImage.status === Image.Ready
                        }
                        Rectangle {
                            anchors.fill: parent
                            border.color: Qt.rgba(1, 1, 1, 0.22)
                            border.width: 1
                            color: Qt.rgba(1, 1, 1, 0.10)
                            radius: 22 * lockContainer.uiScale
                            visible: avatarImage.status !== Image.Ready

                            LucideIcon {
                                anchors.centerIn: parent
                                icon: "user"
                                size: 34 * lockContainer.uiScale
                                color: "white"
                                opacity: 0.85
                            }
                        }
                    }

                    Text {
                        text: SystemInfo.username
                        font.family: Theme.fontName
                        font.pixelSize: 17 * lockContainer.uiScale
                        font.bold: true
                        color: "white"
                        opacity: 0.92
                        Layout.alignment: Qt.AlignHCenter
                    }

                    // Dynamic Small-Squares Password Input
                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 260 * lockContainer.uiScale
                        height: 44 * lockContainer.uiScale
                        radius: Theme.radius
                        color: Qt.rgba(1, 1, 1, 0.10)
                        border.width: 1
                        border.color: passwordInput.hasError
                            ? Theme.color1
                            : (passwordInput.activeFocus ? Theme.selected : Qt.rgba(1, 1, 1, 0.18))
                        clip: true

                        Behavior on border.color {
                            AnimColor { type: Anim.FastEffects }
                        }

                        // Hidden TextField captures actual keyboard input
                        TextField {
                            id: passwordInput
                            property bool hasError: false

                            anchors.fill: parent
                            opacity: 0
                            echoMode: TextInput.Password
                            enabled: !lockContainer.isAuthenticating
                            background: Item {}

                            onAccepted: lockContainer.submitPassword()
                            Component.onCompleted: forceActiveFocus()
                        }

                        // Auto-generated small squares per typed character
                        Row {
                            anchors.centerIn: parent
                            spacing: 6 * lockContainer.uiScale
                            visible: passwordInput.text.length > 0 && !lockContainer.isAuthenticating

                            Repeater {
                                model: Math.min(passwordInput.text.length, 16)

                                Rectangle {
                                    width: 10 * lockContainer.uiScale
                                    height: 10 * lockContainer.uiScale
                                    radius: 3 * lockContainer.uiScale
                                    color: passwordInput.hasError ? Theme.color1 : Theme.selected
                                    scale: 0.4
                                    Component.onCompleted: scale = 1.0

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: 120
                                            easing.type: Easing.OutBack
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: lockContainer.isAuthenticating ? "Unlocking..." : "Enter password"
                            color: Qt.rgba(1, 1, 1, 0.45)
                            font.family: Theme.fontName
                            font.pixelSize: 13 * lockContainer.uiScale
                            visible: passwordInput.text.length === 0 || lockContainer.isAuthenticating
                        }
                    }

                    Text {
                        id: errorText
                        Layout.alignment: Qt.AlignHCenter
                        color: Theme.color1
                        font.family: Theme.fontName
                        font.pixelSize: 12 * lockContainer.uiScale
                        opacity: 0
                        Behavior on opacity {
                            Anim { type: Anim.DefaultEffects }
                        }
                    }
                }
            }

            // ── Bottom ONLY: Thin, Sleek Full-width Cava Spectrum ─
            Canvas {
                id: lockCavaCanvas
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 85 * lockContainer.uiScale
                visible: MediaService.isPlaying

                renderTarget: Canvas.FramebufferObject
                renderStrategy: Canvas.Threaded

                property var _smoothed: []

                Connections {
                    target: AudioVisualizer
                    function onBarsChanged() {
                        if (lockCavaCanvas.visible)
                            lockCavaCanvas.requestPaint();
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

                    const count = 120;
                    if (_smoothed.length !== count)
                        _smoothed = new Array(count).fill(0);

                    const gap = 4 * lockContainer.uiScale;
                    const barW = Math.max(2, (w - gap * (count - 1)) / count);
                    const rawMax = 500;

                    for (let i = 0; i < count; i++) {
                        let raw = 0;
                        if (bars && bars.length > 0) {
                            const normIdx = Math.abs((i / (count - 1)) * 2.0 - 1.0);
                            const pos = normIdx * (bars.length - 1);
                            const i0 = Math.floor(pos);
                            const i1 = Math.min(bars.length - 1, i0 + 1);
                            const frac = pos - i0;
                            raw = (bars[i0] ?? 0) * (1 - frac) + (bars[i1] ?? 0) * frac;
                        }

                        const norm = Math.min(1.0, Math.max(0.03, raw / rawMax));
                        _smoothed[i] = _smoothed[i] * 0.45 + norm * 0.55;

                        const barH = Math.max(3 * lockContainer.uiScale, _smoothed[i] * h);
                        const x = i * (barW + gap);
                        const y = h - barH;

                        const grad = ctx.createLinearGradient(x, h, x, y);
                        grad.addColorStop(0, Qt.rgba(Theme.color6.r, Theme.color6.g, Theme.color6.b, 0.25).toString());
                        grad.addColorStop(1, Qt.rgba(Theme.selected.r, Theme.selected.g, Theme.selected.b, 0.85).toString());

                        ctx.fillStyle = grad;
                        ctx.beginPath();
                        ctx.roundedRect(x, y, barW, barH + 4, barW / 2, barW / 2);
                        ctx.fill();
                    }
                }
            }
        }
    }
}
