import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import "widgets"
import "widgets/Workspaces"
import "widgets/InternalTrayWidget"

Item {
    id: myBar

    readonly property real _floatMargin: Theme.isFloatingBar ? Math.max(6, Theme.barFloatingMargin) : 0
    readonly property real _barInnerHeight: Theme.scaledBarHeight(QsWindow.window?.screen) - 6

    anchors {
        left: parent.left
        right: parent.right
        top: parent.top
    }
    height: Theme.barStyle === "docked" ? Theme.scaledBarHeight(QsWindow.window?.screen) : (Theme.scaledBarHeight(QsWindow.window?.screen) + _floatMargin + 6)

    // Exposed targets for ScreenBorder.qml input masking
    readonly property alias leftIslandTarget: leftIsland
    readonly property alias centerIslandTarget: centerIsland
    readonly property alias rightIslandTarget: rightIsland
    readonly property alias floatingPillTarget: floatingPillBg
    readonly property alias dockedBarTarget: dockedBg

    // ── 1. Classic Docked Background ────────────────────────────────
    Rectangle {
        id: dockedBg
        anchors.fill: parent
        color: Theme.background
        visible: Theme.barStyle === "docked"
        z: -1
    }

    // ── 2. Unified Floating Pill Background ──────────────────────────
    Rectangle {
        id: floatingPillBg
        anchors {
            top: parent.top
            topMargin: myBar._floatMargin
            left: parent.left
            leftMargin: myBar._floatMargin + 6
            right: parent.right
            rightMargin: myBar._floatMargin + 6
        }
        height: myBar._barInnerHeight
        radius: height / 2
        color: Theme.background
        border.width: Theme.widgetBorderWidth
        border.color: Theme.borderColor
        visible: Theme.barStyle === "pill"
        z: -1

        Behavior on radius {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }

    // ── 3. Content Area ──────────────────────────────────────────────
    Item {
        id: contentArea
        anchors {
            top: parent.top
            topMargin: myBar._floatMargin
            left: parent.left
            right: parent.right
        }
        height: myBar._barInnerHeight

        // Gap kept clear between each cluster and the clock
        readonly property real clusterClockGap: 10

        // ── 4. Split Islands Backgrounds ─────────────────────────────
        Rectangle {
            id: leftIsland
            anchors {
                left: leftCluster.left
                leftMargin: -12
                right: leftCluster.right
                rightMargin: -12
                top: contentArea.top
                bottom: contentArea.bottom
            }
            radius: height / 2
            color: Theme.background
            border.width: Theme.widgetBorderWidth
            border.color: Theme.borderColor
            visible: Theme.barStyle === "islands"
            z: -1

            Behavior on radius {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            id: centerIsland
            anchors {
                left: clockWidget.left
                leftMargin: -14
                right: clockWidget.right
                rightMargin: -14
                top: contentArea.top
                bottom: contentArea.bottom
            }
            radius: height / 2
            color: Theme.background
            border.width: Theme.widgetBorderWidth
            border.color: Theme.borderColor
            visible: Theme.barStyle === "islands"
            z: -1

            Behavior on radius {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }

        Rectangle {
            id: rightIsland
            anchors {
                left: rightCluster.left
                leftMargin: -12
                right: rightCluster.right
                rightMargin: -12
                top: contentArea.top
                bottom: contentArea.bottom
            }
            radius: height / 2
            color: Theme.background
            border.width: Theme.widgetBorderWidth
            border.color: Theme.borderColor
            visible: Theme.barStyle === "islands"
            z: -1

            Behavior on radius {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }

        // ── Clock (Center) ───────────────────────────────────────────
        Clock {
            id: clockWidget
            anchors.centerIn: parent
        }

        // ── Left cluster ─────────────────────────────────────────────
        RowLayout {
            id: leftCluster
            anchors {
                left: parent.left
                leftMargin: Theme.isFloatingBar ? (myBar._floatMargin + 18) : 20
                verticalCenter: parent.verticalCenter
            }
            spacing: 12
            clip: true

            readonly property real availableWidth: Math.max(0, clockWidget.x - contentArea.clusterClockGap - x)
            width: Math.min(implicitWidth, availableWidth)

            LauncherButton {
                id: launcherButton
            }
            Workspaces {
                id: workspacesWidget
            }
            ActiveWindow {
                id: activeWindowWidget
                Layout.maximumWidth: Theme.barStyle === "islands" ? 220 : 360
                Layout.fillWidth: Theme.barStyle !== "islands"
                Layout.minimumWidth: 0
            }
        }

        // ── Right cluster ────────────────────────────────────────────
        RowLayout {
            id: rightCluster
            anchors {
                right: parent.right
                rightMargin: Theme.isFloatingBar ? (myBar._floatMargin + 18) : 20
                verticalCenter: parent.verticalCenter
            }
            spacing: 12
            clip: true

            readonly property real availableWidth: Math.max(0, contentArea.width - (clockWidget.x + clockWidget.width) - contentArea.clusterClockGap - (contentArea.width - x - width))
            width: Math.min(implicitWidth, availableWidth)

            RecordingIndicator {
                id: recordingIndicator
            }
            TrayWidget {
                id: sysTrayWidget
            }
            BatteryWidget {
                id: batteryWidget
            }
            AudioWidget {
                id: audioWidget
            }
            KeyboardWidget {
                id: keyboardWidget
            }
            InternalTrayWidget {
                id: internalSystemTrayWidget
            }
            PowerButton {
                id: powerButton
            }
        }
    }
}
