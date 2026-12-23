import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import qs.core
import qs.services

Item {
    id: root
    property real uiScale: 1.0

    anchors.fill: parent
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight

    property real ringOuter: 290 * uiScale
    property real artSize: ringOuter * 0.6
    property real rowSpacing: 40 * uiScale
    property real strokeSize: Math.max(6, ringOuter * 0.05)
    property real trackRadius: (ringOuter - strokeSize) / 2
    property bool dropdownOpen: false
    property alias onlineSearchText: onlineInput.text

    TapHandler {
        enabled: root.dropdownOpen
        onTapped: root.dropdownOpen = false
    }

    function formatTime(position) {
        let seconds = (MediaService.length > 10000) ? Math.floor(position / 1000000) : Math.floor(position);
        let m = Math.floor(seconds / 60);
        let s = seconds % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    RowLayout {
        id: content
        anchors.fill: parent
        spacing: root.rowSpacing

        Item {
            id: artWrapper
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredHeight: root.ringOuter
            Layout.preferredWidth: root.ringOuter

            Rectangle {
                id: glow
                anchors.centerIn: parent
                color: Theme.selected
                height: root.artSize + (20 * root.uiScale)
                opacity: 0.15 + (AudioVisualizer.bass / 2000)
                radius: width / 2
                scale: Math.max(1.0, 1.0 + (AudioVisualizer.bass / 3000))
                width: height

                Behavior on opacity {
                    Anim {
                        type: Anim.FastEffects
                    }
                }
                Behavior on scale {
                    Anim {
                        type: Anim.FastEffects
                    }
                }
            }

            Item {
                anchors.centerIn: parent
                height: root.artSize
                width: root.artSize

                Image {
                    id: coverImage
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    source: MediaService.albumArt
                    asynchronous: true
                    cache: false
                    visible: false

                    sourceSize.width: root.artSize * 2
                    sourceSize.height: root.artSize * 2
                }
                Rectangle {
                    id: circleMask
                    anchors.fill: parent
                    color: "black"
                    radius: width / 2
                    visible: false
                }
                OpacityMask {
                    anchors.fill: parent
                    maskSource: circleMask
                    source: coverImage
                    visible: MediaService.albumArt !== ""
                }
                Rectangle {
                    anchors.fill: parent
                    border.color: Theme.borderColor
                    border.width: 3
                    color: "transparent"
                    radius: width / 2
                    visible: MediaService.albumArt !== ""
                }
                Rectangle {
                    anchors.fill: parent
                    border.color: Theme.borderColor
                    border.width: 3
                    color: Theme.background
                    radius: width / 2
                    visible: MediaService.albumArt === ""

                    LucideIcon {
                        anchors.centerIn: parent
                        color: Theme.foreground
                        size: Math.max(24, root.artSize * 0.35)
                        opacity: 0.3
                        icon: "music"
                    }
                }
            }
        }

        ColumnLayout {
            id: rightCol
            Layout.preferredWidth: root.ringOuter * 1.6
            spacing: Math.max(6, root.ringOuter * 0.06)

            // ── Player switcher ────────────────────────────────────
            Item {
                Layout.alignment: Qt.AlignCenter
                height: 30 * root.uiScale
                width: contentRow.implicitWidth

                readonly property bool switcherEnabled: MediaService.list.length > 1
                readonly property bool isHovered: playerHover.hovered

                RowLayout {
                    id: contentRow
                    anchors.centerIn: parent
                    opacity: parent.isHovered || root.dropdownOpen ? 1.0 : 0.7
                    spacing: 8 * root.uiScale
                    Behavior on opacity {
                        Anim {
                            type: Anim.FastEffects
                        }
                    }

                    Text {
                        color: Theme.selected
                        font.family: Theme.fontName
                        font.pixelSize: 14 * root.uiScale
                        text: Icons.getPlayerIcon(MediaService.active)
                    }
                    Text {
                        color: Theme.foreground
                        elide: Text.ElideRight
                        font.bold: true
                        font.family: Theme.fontName
                        font.letterSpacing: 2.
                        font.pixelSize: 11 * root.uiScale
                        text: MediaService.hasPlayer ? MediaService.active.identity.toUpperCase() : "NO ACTIVE PLAYER"
                    }
                    LucideIcon {
                        color: Theme.selected
                        size: 22 * root.uiScale
                        opacity: 0.7
                        icon: root.dropdownOpen ? "chevron-up" : "chevron-down"
                        visible: MediaService.list.length > 1
                    }
                }

                HoverHandler {
                    id: playerHover
                    enabled: parent.switcherEnabled
                    cursorShape: parent.switcherEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                }
                TapHandler {
                    enabled: parent.switcherEnabled
                    onTapped: {
                        root.dropdownOpen = !root.dropdownOpen;
                    }
                }

                Popup {
                    id: playerDropdown
                    padding: 5 * root.uiScale
                    width: 160 * root.uiScale
                    x: (parent.width - width)
                    y: parent.height + (5 * root.uiScale)

                    closePolicy: Popup.NoAutoClose
                    visible: root.dropdownOpen

                    background: Rectangle {
                        border.color: Theme.borderColor
                        border.width: 1
                        color: Theme.backgroundAlt
                        radius: 8 * root.uiScale
                    }
                    contentItem: ColumnLayout {
                        spacing: 4 * root.uiScale

                        Repeater {
                            model: MediaService.list

                            delegate: Rectangle {
                                id: playerDelegate
                                readonly property bool isHovered: dropHover.hovered

                                Layout.fillWidth: true
                                color: isHovered ? Theme.selected : "transparent"
                                height: 32 * root.uiScale
                                radius: 6 * root.uiScale
                                Behavior on color {
                                    AnimColor {
                                        type: Anim.FastEffects
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    color: playerDelegate.isHovered ? Theme.background : Theme.foreground
                                    font.bold: true
                                    font.family: Theme.fontName
                                    font.letterSpacing: 1.5
                                    font.pixelSize: 11 * root.uiScale
                                    text: MediaService.getIdentity(modelData).toUpperCase()
                                    Behavior on color {
                                        AnimColor {
                                            type: Anim.FastEffects
                                        }
                                    }
                                }

                                HoverHandler {
                                    id: dropHover
                                    cursorShape: Qt.PointingHandCursor
                                }
                                TapHandler {
                                    onTapped: {
                                        MediaService.selectPlayer(index);
                                        root.dropdownOpen = false;
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── Title + artist ──────────────────────────────────────
            ColumnLayout {
                Layout.alignment: Qt.AlignCenter
                Layout.fillWidth: true
                spacing: 2 * root.uiScale

                Text {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0
                    color: Theme.foreground
                    elide: Text.ElideRight
                    font.bold: true
                    font.family: Theme.fontName
                    font.pixelSize: 34 * root.uiScale
                    horizontalAlignment: Text.AlignHCenter
                    maximumLineCount: 2
                    text: MediaService.title
                    wrapMode: Text.Wrap
                }
                Text {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0
                    color: Theme.foreground
                    elide: Text.ElideRight
                    font.family: Theme.fontName
                    font.pixelSize: 24 * root.uiScale
                    horizontalAlignment: Text.AlignHCenter
                    opacity: 0.7
                    text: MediaService.artist !== "" ? MediaService.artist : "Unknown Artist"
                }
            }

            // ── Time ─────────────────────────────────────────────────
            RowLayout {
                Layout.alignment: Qt.AlignCenter
                spacing: 8 * root.uiScale

                Text {
                    color: Theme.selected
                    font.bold: true
                    font.family: Theme.fontName
                    font.pixelSize: 11 * root.uiScale
                    text: formatTime(MediaService.position)
                }
                Text {
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 11 * root.uiScale
                    opacity: 0.3
                    text: "/"
                }
                Text {
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 11 * root.uiScale
                    opacity: 0.7
                    text: root.formatTime(MediaService.length)
                }
            }

            MediaSlider {
                id: bigMediaSlider
                Layout.fillWidth: true
            }

            // ── Transport controls ──────────────────────────────────
            RowLayout {
                Layout.alignment: Qt.AlignCenter
                Layout.topMargin: Math.max(4, root.ringOuter * 0.06)
                spacing: Math.max(14, root.ringOuter * 0.16)

                IconButton {
                    icon: "skip-back"
                    flat: true
                    size: Math.max(20, root.ringOuter * 0.10)
                    iconSize: Math.max(20, root.ringOuter * 0.10)
                    fixedIconColor: Theme.foreground
                    idleOpacity: 0.6
                    onTapped: MediaService.previous()
                }

                IconButton {
                    id: bigPlayBtn
                    readonly property real btnSize: Math.min(65 * root.uiScale, Math.max(45 * root.uiScale, root.ringOuter * 0.35))

                    icon: Icons.getPlayPauseIcon(MediaService.isPlaying)
                    size: btnSize
                    iconSize: btnSize * 0.45
                    radius: btnSize / 2
                    normalColor: Theme.selected
                    activeSolid: true
                    isActive: true
                    contrastColor: Theme.background
                    scale: pressed ? 0.9 : 1.0
                    Behavior on scale {
                        Anim {
                            type: Anim.FastEffects
                        }
                    }
                    onTapped: MediaService.togglePlayPause()
                }

                IconButton {
                    icon: "skip-forward"
                    flat: true
                    size: Math.max(20, root.ringOuter * 0.10)
                    iconSize: Math.max(20, root.ringOuter * 0.10)
                    fixedIconColor: Theme.foreground
                    idleOpacity: 0.6
                    onTapped: MediaService.next()
                }
            }

            // ── Online low-RAM stream search (mpv + yt-dlp) ─────────
            Rectangle {
                id: onlineSearchBar
                Layout.fillWidth: true
                Layout.topMargin: 8 * root.uiScale
                height: 38 * root.uiScale
                radius: height / 2
                color: Theme.backgroundAlt
                border.width: 1
                border.color: onlineInput.activeFocus ? Theme.selected : Qt.rgba(Theme.borderColor.r, Theme.borderColor.g, Theme.borderColor.b, 0.5)

                Rectangle {
                    id: suggestionsBox
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.top
                    anchors.bottomMargin: 6 * root.uiScale
                    height: sugCol.implicitHeight + (12 * root.uiScale)
                    z: 50
                    visible: OnlineMusicService.suggestions.length > 0 && onlineInput.text.trim().length >= 2
                    color: Theme.backgroundAlt
                    radius: Theme.radius
                    border.width: 1
                    border.color: Theme.borderColor

                    ColumnLayout {
                        id: sugCol
                        anchors.fill: parent
                        anchors.margins: 6 * root.uiScale
                        spacing: 4 * root.uiScale

                        Repeater {
                            model: OnlineMusicService.suggestions

                            Rectangle {
                                id: sugRow
                                required property var modelData
                                Layout.fillWidth: true
                                height: 42 * root.uiScale
                                radius: Theme.radius * 0.75
                                color: sugMouse.containsMouse ? Qt.rgba(Theme.selected.r, Theme.selected.g, Theme.selected.b, 0.18) : "transparent"

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10 * root.uiScale
                                    anchors.rightMargin: 10 * root.uiScale
                                    spacing: 8 * root.uiScale

                                    LucideIcon {
                                        icon: "music"
                                        size: 14 * root.uiScale
                                        color: sugMouse.containsMouse ? Theme.selected : Theme.foregroundAlt
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text {
                                            Layout.fillWidth: true
                                            text: sugRow.modelData.title
                                            color: sugMouse.containsMouse ? Theme.selected : Theme.foreground
                                            font.family: Theme.fontName
                                            font.pixelSize: 12 * root.uiScale
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: sugRow.modelData.duration !== ""
                                                ? `${sugRow.modelData.channel} • ${sugRow.modelData.duration}`
                                                : sugRow.modelData.channel
                                            color: Theme.foregroundAlt
                                            opacity: 0.7
                                            font.family: Theme.fontName
                                            font.pixelSize: 10 * root.uiScale
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                MouseArea {
                                    id: sugMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        OnlineMusicService.playUrl(sugRow.modelData.url, sugRow.modelData.title);
                                        root.onlineSearchText = "";
                                    }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12 * root.uiScale
                    anchors.rightMargin: 8 * root.uiScale
                    spacing: 8 * root.uiScale

                    LucideIcon {
                        icon: (OnlineMusicService.isStarting || OnlineMusicService.isSearching) ? "loader" : "search"
                        size: 15 * root.uiScale
                        color: Theme.selected

                        RotationAnimation on rotation {
                            running: OnlineMusicService.isStarting || OnlineMusicService.isSearching
                            loops: Animation.Infinite
                            from: 0
                            to: 360
                            duration: 900
                        }
                    }

                    TextField {
                        id: onlineInput
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 12 * root.uiScale
                        verticalAlignment: TextInput.AlignVCenter
                        placeholderText: ""
                        background: Item {}

                        onTextChanged: OnlineMusicService.requestSuggestions(text)
                        onAccepted: {
                            if (text.trim() !== "")
                                OnlineMusicService.playQuery(text);
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            text: OnlineMusicService.statusText !== "" ? OnlineMusicService.statusText : "Stream online (no browser)..."
                            color: Theme.foregroundAlt
                            opacity: 0.55
                            font.family: Theme.fontName
                            font.pixelSize: 12 * root.uiScale
                            visible: onlineInput.text.length === 0
                        }
                    }

                    LucideIcon {
                        icon: "play"
                        size: 15 * root.uiScale
                        color: playHover.hovered ? Theme.selected : Theme.foreground
                        HoverHandler {
                            id: playHover
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: {
                                if (onlineInput.text.trim() !== "")
                                    OnlineMusicService.playQuery(onlineInput.text);
                            }
                        }
                    }

                    LucideIcon {
                        visible: OnlineMusicService.currentQuery !== ""
                        icon: "square"
                        size: 13 * root.uiScale
                        color: stopHover.hovered ? Theme.color1 : Theme.foregroundAlt
                        HoverHandler {
                            id: stopHover
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: {
                                OnlineMusicService.stop();
                                OnlineMusicService.currentQuery = "";
                            }
                        }
                    }
                }
            }
        }
    }
}
