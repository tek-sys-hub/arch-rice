import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services

PanelWindow {
    id: powerMenu

    visible: ShellState.powerMenuOpened || railTranslate.x < (railPanel.width - 1)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    readonly property real uiScale: Theme.scaleFor(screen)
    property int currentIndex: 0

    onVisibleChanged: {
        if (ShellState.powerMenuOpened)
            currentIndex = 0;
    }

    readonly property var actionsModel: [
        {
            icon: "lock",
            label: "Lock",
            action: () => { ShellState.isLocked = true; },
            color: Theme.color4
        },
        {
            icon: "moon",
            label: "Suspend",
            action: () => PowerService.suspend(),
            color: Theme.color3
        },
        {
            icon: "log-out",
            label: "Logout",
            action: () => PowerService.logout(),
            color: Theme.color5
        },
        {
            icon: "refresh-cw",
            label: "Reboot",
            action: () => PowerService.reboot(),
            color: Theme.color2
        },
        {
            icon: "power",
            label: "Shutdown",
            action: () => PowerService.poweroff(),
            color: Theme.color1
        }
    ]

    function _activateCurrent() {
        const item = powerMenu.actionsModel[powerMenu.currentIndex];
        if (!item)
            return;
        ShellState.powerMenuOpened = false;
        item.action();
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Shortcut {
        sequence: "Escape"
        onActivated: ShellState.powerMenuOpened = false
    }
    Shortcut {
        sequence: "Up"
        onActivated: powerMenu.currentIndex = (powerMenu.currentIndex - 1 + powerMenu.actionsModel.length) % powerMenu.actionsModel.length
    }
    Shortcut {
        sequence: "Down"
        onActivated: powerMenu.currentIndex = (powerMenu.currentIndex + 1) % powerMenu.actionsModel.length
    }
    Shortcut {
        sequence: "Return"
        onActivated: powerMenu._activateCurrent()
    }
    Shortcut {
        sequence: "Enter"
        onActivated: powerMenu._activateCurrent()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.powerMenuOpened = false
    }

    // Right-edge vertical icon rail flush with the right bezel (rounded left, flat right)
    Rectangle {
        id: railPanel

        anchors.right: parent.right
        anchors.rightMargin: Theme.screenBorderSize - Theme.widgetBorderWidth
        anchors.verticalCenter: parent.verticalCenter

        width: 68 * powerMenu.uiScale
        height: railCol.implicitHeight + (24 * powerMenu.uiScale)
        topLeftRadius: Theme.radius
        bottomLeftRadius: Theme.radius
        topRightRadius: 0
        bottomRightRadius: 0
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 1.0)
        border.color: Theme.borderColor
        border.width: Theme.widgetBorderWidth

        opacity: ShellState.powerMenuOpened ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
        transform: Translate {
            id: railTranslate
            x: ShellState.powerMenuOpened ? 0 : railPanel.width
            Behavior on x {
                NumberAnimation {
                    duration: 240
                    easing.type: Easing.OutCubic
                }
            }
        }

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: railCol
            anchors.centerIn: parent
            spacing: 10 * powerMenu.uiScale

            Repeater {
                model: powerMenu.actionsModel

                Rectangle {
                    id: railBtn
                    required property var modelData
                    required property int index

                    readonly property bool isHighlighted: btnHover.hovered || index === powerMenu.currentIndex

                    width: 48 * powerMenu.uiScale
                    height: 48 * powerMenu.uiScale
                    radius: Theme.radius
                    color: isHighlighted
                        ? Qt.rgba(modelData.color.r, modelData.color.g, modelData.color.b, 0.22)
                        : Theme.backgroundAlt
                    border.width: 1
                    border.color: isHighlighted ? modelData.color : "transparent"

                    Behavior on color { AnimColor { type: Anim.FastEffects } }
                    Behavior on border.color { AnimColor { type: Anim.FastEffects } }

                    LucideIcon {
                        anchors.centerIn: parent
                        icon: railBtn.modelData.icon
                        size: 22 * powerMenu.uiScale
                        color: railBtn.isHighlighted ? railBtn.modelData.color : Theme.foreground
                    }

                    HoverHandler {
                        id: btnHover
                        cursorShape: Qt.PointingHandCursor
                        onHoveredChanged: {
                            if (hovered)
                                powerMenu.currentIndex = railBtn.index;
                        }
                    }
                    TapHandler {
                        onTapped: {
                            powerMenu.currentIndex = railBtn.index;
                            powerMenu._activateCurrent();
                        }
                    }
                }
            }
        }
    }
}
