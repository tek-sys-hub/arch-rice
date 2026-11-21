import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects
import qs.core
import qs.services

Item {
    id: root
    property real uiScale: 1.0

    property string _search: ""

    readonly property var allWallpapers: ThemeActions.wallpapers.concat(ThemeActions.liveWallpapers)

    readonly property var filteredWallpapers: {
        if (root._search === "")
            return root.allWallpapers;
        const q = root._search.toLowerCase();
        return root.allWallpapers.filter(w => w.name.toLowerCase().includes(q));
    }

    Component.onCompleted: {
        ThemeActions.fetchWallpapers();
        ThemeActions.fetchLiveWallpapers();
    }

    CustomScrollView {
        anchors.fill: parent
        clip: true
        uiScale: root.uiScale

        ColumnLayout {
            width: parent.width
            spacing: 20 * root.uiScale

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 4 * root.uiScale
            }

            // ── Current Lock Screen Wallpaper Banner ─────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
                spacing: 10 * root.uiScale

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: "Lock Screen Wallpaper"
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 13 * root.uiScale
                        font.bold: true
                    }

                    Rectangle {
                        visible: LockScreenService.hasCustomWallpaper
                        width: resetText.implicitWidth + (20 * root.uiScale)
                        height: 26 * root.uiScale
                        radius: Theme.radius
                        color: resetHover.hovered ? Theme.color1 : Theme.backgroundAlt
                        border.width: 1
                        border.color: resetHover.hovered ? Theme.color1 : Theme.borderColor

                        Text {
                            id: resetText
                            anchors.centerIn: parent
                            text: "Use Desktop"
                            color: resetHover.hovered ? Theme.background : Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 11 * root.uiScale
                            font.bold: true
                        }
                        HoverHandler {
                            id: resetHover
                            cursorShape: Qt.PointingHandCursor
                        }
                        TapHandler {
                            onTapped: LockScreenService.resetToDesktop()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 120 * root.uiScale
                    radius: Theme.radius
                    color: Theme.backgroundAlt
                    border.width: 1
                    border.color: Theme.borderColor

                    Image {
                        id: previewImg
                        anchors.fill: parent
                        anchors.margins: 1
                        source: LockScreenService.previewImage
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: false
                    }
                    Rectangle {
                        id: previewMask
                        anchors.fill: previewImg
                        radius: Theme.radius
                        visible: false
                    }
                    OpacityMask {
                        anchors.fill: previewImg
                        source: previewImg
                        maskSource: previewMask
                    }
                }

                Text {
                    text: LockScreenService.hasCustomWallpaper
                        ? "Custom lock screen wallpaper active"
                        : "Currently mirroring your desktop wallpaper"
                    color: Theme.foreground
                    opacity: 0.55
                    font.family: Theme.fontName
                    font.pixelSize: 11 * root.uiScale
                }
            }

            InfoDivider {
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
            }

            // ── Wallpaper Picker Grid ─────────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
                spacing: 12 * root.uiScale

                SearchBar {
                    Layout.fillWidth: true
                    placeholderText: "Search lock wallpapers..."
                    uiScale: root.uiScale
                    onTextChanged: root._search = text
                }

                GridView {
                    id: wpGrid
                    Layout.fillWidth: true
                    Layout.preferredHeight: contentHeight
                    interactive: false
                    clip: true
                    cellWidth: Math.floor(width / 3)
                    cellHeight: 100 * root.uiScale
                    model: root.filteredWallpapers
                    cacheBuffer: 200

                    delegate: Item {
                        id: wpDelegate
                        required property var modelData
                        readonly property bool isSelected: LockScreenService.hasCustomWallpaper && LockScreenService.wallpaperPath === modelData.path

                        width: wpGrid.cellWidth
                        height: wpGrid.cellHeight

                        ColumnLayout {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 4 * root.uiScale
                            width: 110 * root.uiScale

                            Rectangle {
                                id: card
                                Layout.preferredWidth: 110 * root.uiScale
                                Layout.preferredHeight: 70 * root.uiScale
                                radius: Theme.radius
                                color: Theme.backgroundAlt
                                border.width: wpDelegate.isSelected ? 2 : 1
                                border.color: wpDelegate.isSelected ? Theme.selected : Theme.borderColor

                                Image {
                                    id: wpImage
                                    anchors.fill: parent
                                    anchors.margins: card.border.width
                                    source: "file://" + (wpDelegate.modelData.thumbnail || wpDelegate.modelData.path)
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: true
                                    visible: false
                                    sourceSize.width: 110 * root.uiScale * 2
                                    sourceSize.height: 70 * root.uiScale * 2
                                }
                                Rectangle {
                                    id: wpImageMask
                                    anchors.fill: wpImage
                                    radius: parent.radius
                                    visible: false
                                }
                                OpacityMask {
                                    anchors.fill: wpImage
                                    source: wpImage
                                    maskSource: wpImageMask
                                }

                                Rectangle {
                                    visible: wpDelegate.modelData.is_live === true
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 5 * root.uiScale
                                    width: liveBadgeText.implicitWidth + (8 * root.uiScale)
                                    height: 16 * root.uiScale
                                    radius: 4 * root.uiScale
                                    color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.82)
                                    border.color: Theme.selected
                                    border.width: 1

                                    Text {
                                        id: liveBadgeText
                                        anchors.centerIn: parent
                                        text: "LIVE"
                                        font.family: Theme.fontName
                                        font.pixelSize: 8 * root.uiScale
                                        font.bold: true
                                        color: Theme.selected
                                    }
                                }

                                HoverHandler {
                                    id: wpHover
                                    cursorShape: Qt.PointingHandCursor
                                }
                                TapHandler {
                                    onTapped: LockScreenService.setWallpaper(wpDelegate.modelData.path, wpDelegate.modelData.thumbnail ?? "")
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: parent.radius
                                    color: Theme.selected
                                    opacity: wpHover.hovered && !wpDelegate.isSelected ? 0.12 : 0
                                    Behavior on opacity {
                                        Anim { type: Anim.FastEffects }
                                    }
                                }
                            }
                            Text {
                                Layout.preferredWidth: 110 * root.uiScale
                                text: wpDelegate.modelData.name
                                color: wpDelegate.isSelected ? Theme.selected : Theme.foreground
                                font.family: Theme.fontName
                                font.pixelSize: 10 * root.uiScale
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 12 * root.uiScale
            }
        }
    }
}
