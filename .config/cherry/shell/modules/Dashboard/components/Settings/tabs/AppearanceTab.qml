import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Dialogs
import Quickshell
import qs.core
import qs.services

Item {
    id: root
    property real uiScale: 1.0

    readonly property var shared: ThemeState.shared
    readonly property var shell: ThemeState.shell

    property string _pendingKey: ""
    property var _pendingValue: null
    property string _pendingScope: "shared"
    property Timer _debounceTimer: Timer {
        interval: 300
        repeat: false
        onTriggered: ThemeActions.setSetting(root._pendingKey, root._pendingValue, root._pendingScope)
    }
    function _debouncedSet(key, value, scope) {
        root._pendingKey = key;
        root._pendingValue = value;
        root._pendingScope = scope;
        root._debounceTimer.restart();
    }

    // Native OS file picker for choosing an avatar image  -  see chat
    // for why a real FileDialog rather than reusing the shell's own
    // @files search provider here. selectedFile comes back as a
    // file:// URL, not a plain path; AvatarService.setAvatarFromUrl
    // handles that conversion.
    FileDialog {
        id: avatarDialog
        title: "Choose profile picture"
        currentFolder: "file://" + Quickshell.env("HOME") + "/Pictures"
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp)"]
        fileMode: FileDialog.OpenFile
        onAccepted: AvatarService.setAvatarFromUrl(selectedFile)
    }

    CustomScrollView {
        anchors.fill: parent
        clip: true
        uiScale: root.uiScale

        ColumnLayout {
            width: parent.width
            spacing: 24 * root.uiScale

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 4 * root.uiScale
            }

            // ── Profile ──────────────────────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
                spacing: 12 * root.uiScale

                Text {
                    text: "Profile"
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 13 * root.uiScale
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14 * root.uiScale

                    Rectangle {
                        width: 64 * root.uiScale
                        height: 64 * root.uiScale
                        radius: width / 2
                        color: Theme.backgroundAlt
                        border.width: 1
                        border.color: Theme.borderColor
                        clip: true

                        Image {
                            anchors.fill: parent
                            visible: AvatarService.hasAvatar
                            source: AvatarService.hasAvatar ? AvatarService.avatarPath : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                        LucideIcon {
                            anchors.centerIn: parent
                            visible: !AvatarService.hasAvatar
                            icon: "user"
                            size: 28 * root.uiScale
                            color: Theme.foreground
                            opacity: 0.4
                        }
                    }

                    ColumnLayout {
                        spacing: 6 * root.uiScale

                        Text {
                            text: "Profile Picture"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                        }
                        Text {
                            text: "Shown on the lock screen and system drawer"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 10 * root.uiScale
                            opacity: 0.5
                        }
                        RowLayout {
                            spacing: 8 * root.uiScale

                            NavTile {
                                icon: "image"
                                label: "Choose..."
                                uiScale: root.uiScale
                                Layout.preferredWidth: 110 * root.uiScale
                                Layout.preferredHeight: 32 * root.uiScale
                                onTapped: {
                                    avatarDialog.open();
                                }
                            }
                            IconButton {
                                icon: "x"
                                size: 32 * root.uiScale
                                iconSize: 14 * root.uiScale
                                visible: AvatarService.hasAvatar
                                normalColor: Theme.backgroundAlt
                                hoverColor: Theme.color1
                                tooltipText: "Remove"
                                onTapped: AvatarService.clearAvatar()
                            }
                        }
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                }
            }

            InfoDivider {
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
            }

            // ── General (shared scope) ──────────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
                spacing: 12 * root.uiScale

                Text {
                    text: "General"
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 13 * root.uiScale
                    font.bold: true
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4 * root.uiScale
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: "Corner Radius"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                        }
                        Text {
                            text: Math.round(radiusSlider.value) + "px"
                            color: Theme.selected
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                            font.bold: true
                        }
                    }
                    CustomSlider {
                        id: radiusSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 40
                        stepSize: 1
                        uiScale: root.uiScale
                        value: root.shared.radius ?? 20
                        onMoved: root._debouncedSet("radius", Math.round(value), "shared")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4 * root.uiScale
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: "Workspaces Per Monitor"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                        }
                        Text {
                            text: Math.round(workspacesSlider.value)
                            color: Theme.selected
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                            font.bold: true
                        }
                    }
                    CustomSlider {
                        id: workspacesSlider
                        Layout.fillWidth: true
                        from: 1
                        to: 20
                        stepSize: 1
                        uiScale: root.uiScale

                        value: root.shared.workspacesPerMonitor ?? 10
                        onMoved: root._debouncedSet("workspacesPerMonitor", Math.round(value), "shared")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6 * root.uiScale
                    Text {
                        text: "Font"
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 13 * root.uiScale
                    }
                    TextField {
                        id: fontField
                        Layout.fillWidth: true
                        text: root.shared.fontName ?? ""
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 13 * root.uiScale
                        selectByMouse: true

                        background: Rectangle {
                            color: Theme.backgroundAlt
                            radius: Theme.radius / 2
                            border.width: 1
                            border.color: fontField.activeFocus ? Theme.selected : Theme.borderColor

                            Behavior on border.color {
                                AnimColor {
                                    type: Anim.FastEffects
                                }
                            }
                        }

                        onEditingFinished: ThemeActions.setSetting("fontName", text, "shared")
                    }
                }
            }

            InfoDivider {
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
            }

            // ── Shell layout (shell scope) ───────────────────────
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 20 * root.uiScale
                Layout.rightMargin: 20 * root.uiScale
                spacing: 14 * root.uiScale

                Text {
                    text: "Shell & Bar Style"
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 13 * root.uiScale
                    font.bold: true
                }

                // ── Presets: "One-Click Rice Themes" ──
                Text {
                    text: "Style Presets"
                    color: Theme.foreground
                    font.family: Theme.fontName
                    font.pixelSize: 11 * root.uiScale
                    opacity: 0.6
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10 * root.uiScale

                    Repeater {
                        model: [
                            {
                                id: "islands",
                                name: "Island Rice",
                                icon: "layout-template",
                                desc: "Split 3-pill waybar with floating margins",
                                barStyle: "islands",
                                barWidgetStyle: "pill",
                                barFloatingMargin: 8,
                                radius: 16,
                                enableWidgetBorders: true,
                                widgetOpacity: 0.9
                            },
                            {
                                id: "pill",
                                name: "Floating Pill",
                                icon: "box",
                                desc: "Unified continuous capsule pill bar",
                                barStyle: "pill",
                                barWidgetStyle: "pill",
                                barFloatingMargin: 10,
                                radius: 20,
                                enableWidgetBorders: true,
                                widgetOpacity: 0.85
                            },
                            {
                                id: "minimal",
                                name: "Minimal Glass",
                                icon: "sparkles",
                                desc: "Transparent bar with floating pill chips",
                                barStyle: "minimal",
                                barWidgetStyle: "pill",
                                barFloatingMargin: 8,
                                radius: 20,
                                enableWidgetBorders: true,
                                widgetOpacity: 0.7
                            },
                            {
                                id: "docked",
                                name: "Classic Docked",
                                icon: "panel-top",
                                desc: "Full-width edge-to-edge docked bar",
                                barStyle: "docked",
                                barWidgetStyle: "rounded",
                                barFloatingMargin: 0,
                                radius: 8,
                                enableWidgetBorders: false,
                                widgetOpacity: 1.0
                            }
                        ]

                        delegate: Rectangle {
                            id: presetCard
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 74 * root.uiScale
                            radius: Theme.radius
                            readonly property bool isCurrent: Theme.barStyle === modelData.barStyle

                            color: isCurrent ? Qt.rgba(Theme.selected.r, Theme.selected.g, Theme.selected.b, 0.14) : (cardMouse.containsMouse ? Theme.backgroundAlt : Qt.rgba(Theme.backgroundAlt.r, Theme.backgroundAlt.g, Theme.backgroundAlt.b, 0.5))
                            border.width: isCurrent ? 2 : 1
                            border.color: isCurrent ? Theme.selected : Theme.borderColor

                            Behavior on color {
                                AnimColor {
                                    type: Anim.FastEffects
                                }
                            }
                            Behavior on border.color {
                                AnimColor {
                                    type: Anim.FastEffects
                                }
                            }

                            MouseArea {
                                id: cardMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    ThemeActions.setSetting("barStyle", presetCard.modelData.barStyle, "shell");
                                    ThemeActions.setSetting("barWidgetStyle", presetCard.modelData.barWidgetStyle, "shell");
                                    ThemeActions.setSetting("barFloatingMargin", presetCard.modelData.barFloatingMargin, "shell");
                                    ThemeActions.setSetting("enableWidgetBorders", presetCard.modelData.enableWidgetBorders, "shell");
                                    ThemeActions.setSetting("widgetOpacity", presetCard.modelData.widgetOpacity, "shell");
                                    ThemeActions.setSetting("radius", presetCard.modelData.radius, "shared");
                                }
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10 * root.uiScale
                                spacing: 4 * root.uiScale

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8 * root.uiScale

                                    LucideIcon {
                                        icon: presetCard.modelData.icon
                                        size: 16 * root.uiScale
                                        color: presetCard.isCurrent ? Theme.selected : Theme.foreground
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: presetCard.modelData.name
                                        color: presetCard.isCurrent ? Theme.selected : Theme.foreground
                                        font.family: Theme.fontName
                                        font.pixelSize: 12 * root.uiScale
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: presetCard.modelData.desc
                                    color: Theme.foreground
                                    font.family: Theme.fontName
                                    font.pixelSize: 9 * root.uiScale
                                    opacity: 0.55
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 2
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }

                // ── Bar Style Selector ──
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6 * root.uiScale

                    Text {
                        text: "Bar Style"
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 12 * root.uiScale
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8 * root.uiScale

                        Repeater {
                            model: [
                                {
                                    key: "islands",
                                    label: "Split Islands"
                                },
                                {
                                    key: "pill",
                                    label: "Floating Pill"
                                },
                                {
                                    key: "docked",
                                    label: "Docked Classic"
                                },
                                {
                                    key: "minimal",
                                    label: "Minimal"
                                }
                            ]

                            delegate: Rectangle {
                                id: styleBtn
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 32 * root.uiScale
                                radius: Theme.radius
                                readonly property bool selected: Theme.barStyle === modelData.key

                                color: selected ? Theme.selected : (btnMouse.containsMouse ? Theme.backgroundAlt : "transparent")
                                border.width: 1
                                border.color: selected ? Theme.selected : Theme.borderColor

                                Behavior on color {
                                    AnimColor {
                                        type: Anim.FastEffects
                                    }
                                }

                                MouseArea {
                                    id: btnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: ThemeActions.setSetting("barStyle", styleBtn.modelData.key, "shell")
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: styleBtn.modelData.label
                                    color: styleBtn.selected ? Theme.background : Theme.foreground
                                    font.family: Theme.fontName
                                    font.pixelSize: 11 * root.uiScale
                                    font.bold: styleBtn.selected
                                }
                            }
                        }
                    }
                }

                // ── Bar Widget Style Selector ──
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6 * root.uiScale

                    Text {
                        text: "Bar Widget Style"
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 12 * root.uiScale
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8 * root.uiScale

                        Repeater {
                            model: [
                                {
                                    key: "pill",
                                    label: "Capsule Pill"
                                },
                                {
                                    key: "rounded",
                                    label: "Rounded Box"
                                },
                                {
                                    key: "flat",
                                    label: "Flat / Ghost"
                                }
                            ]

                            delegate: Rectangle {
                                id: wStyleBtn
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 32 * root.uiScale
                                radius: modelData.key === "pill" ? height / 2 : Theme.radius
                                readonly property bool selected: Theme.barWidgetStyle === modelData.key

                                color: selected ? Theme.selected : (wBtnMouse.containsMouse ? Theme.backgroundAlt : "transparent")
                                border.width: 1
                                border.color: selected ? Theme.selected : Theme.borderColor

                                Behavior on color {
                                    AnimColor {
                                        type: Anim.FastEffects
                                    }
                                }

                                MouseArea {
                                    id: wBtnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: ThemeActions.setSetting("barWidgetStyle", wStyleBtn.modelData.key, "shell")
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: wStyleBtn.modelData.label
                                    color: wStyleBtn.selected ? Theme.background : Theme.foreground
                                    font.family: Theme.fontName
                                    font.pixelSize: 11 * root.uiScale
                                    font.bold: wStyleBtn.selected
                                }
                            }
                        }
                    }
                }

                // ── Floating Margin Slider ──
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4 * root.uiScale
                    opacity: (root.shell.barStyle ?? "islands") !== "docked" ? 1.0 : 0.4
                    enabled: (root.shell.barStyle ?? "islands") !== "docked"

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: "Floating Bar Margin"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 12 * root.uiScale
                        }
                        Text {
                            text: Math.round(floatMarginSlider.value) + "px"
                            color: Theme.selected
                            font.family: Theme.fontName
                            font.pixelSize: 12 * root.uiScale
                            font.bold: true
                        }
                    }
                    CustomSlider {
                        id: floatMarginSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 24
                        stepSize: 1
                        uiScale: root.uiScale
                        value: root.shell.barFloatingMargin ?? 8
                        onMoved: root._debouncedSet("barFloatingMargin", Math.round(value), "shell")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4 * root.uiScale
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: "Bar Height"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                        }
                        Text {
                            text: Math.round(barHeightSlider.value) + "px"
                            color: Theme.selected
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                            font.bold: true
                        }
                    }
                    CustomSlider {
                        id: barHeightSlider
                        Layout.fillWidth: true
                        from: 30
                        to: 80
                        stepSize: 1
                        uiScale: root.uiScale

                        value: root.shell.barHeight ?? 50
                        onMoved: root._debouncedSet("barHeight", Math.round(value), "shell")
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: "Enable Widget Borders"
                        color: Theme.foreground
                        font.family: Theme.fontName
                        font.pixelSize: 13 * root.uiScale
                    }
                    ToggleSwitch {
                        checked: root.shell.enableWidgetBorders ?? true
                        uiScale: root.uiScale
                        onToggled: ThemeActions.setSetting("enableWidgetBorders", !checked, "shell")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4 * root.uiScale
                    opacity: enabled ? 1.0 : 0.4

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: "Screen Border Size"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                        }
                        Text {
                            text: Math.round(screenBorderSlider.value) + "px"
                            color: Theme.selected
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                            font.bold: true
                        }
                    }
                    CustomSlider {
                        id: screenBorderSlider
                        Layout.fillWidth: true
                        from: 1
                        to: 20
                        stepSize: 1
                        uiScale: root.uiScale

                        value: root.shell.screenBorderSize ?? 10
                        onMoved: root._debouncedSet("screenBorderSize", Math.round(value), "shell")
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4 * root.uiScale
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: "Widget Opacity"
                            color: Theme.foreground
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                        }
                        Text {
                            text: widgetOpacitySlider.value.toFixed(2)
                            color: Theme.selected
                            font.family: Theme.fontName
                            font.pixelSize: 13 * root.uiScale
                            font.bold: true
                        }
                    }
                    CustomSlider {
                        id: widgetOpacitySlider
                        Layout.fillWidth: true
                        from: 0.0
                        to: 1.0
                        uiScale: root.uiScale
                        value: root.shell.widgetOpacity ?? 1.0
                        onMoved: root._debouncedSet("widgetOpacity", value, "shell")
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
