import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core
import qs.services
import "widgets"
import "../Dashboard/components/Settings"

Item {
    id: root
    readonly property real uiScale: Theme.scaleFor(QsWindow.window?.screen)
    property bool settingsOpen: false

    anchors.fill: parent

    ColumnLayout {
        id: mainColumn
        anchors.fill: parent
        spacing: 12
        visible: !root.settingsOpen

        SystemDrawerHeader {
            Layout.fillWidth: true
            // fillHeight removed  -  this widget's implicitHeight already
            // reflects its real content size; it doesn't need to grow.
            uiScale: root.uiScale
            onOpenSettingsRequested: root.settingsOpen = true
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderColor
            opacity: 0.35
        }

        SystemDrawerUpdates {
            Layout.fillWidth: true
            uiScale: root.uiScale
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderColor
            opacity: 0.35
            visible: BatteryService.hasBattery
        }

        BatteryCard {
            Layout.fillWidth: true
            uiScale: root.uiScale
            visible: BatteryService.hasBattery
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderColor
            opacity: 0.35
        }

        GitHubContributionsCard {
            Layout.fillWidth: true
            uiScale: root.uiScale
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderColor
            opacity: 0.35
        }

        // The ONLY fillHeight child now  -  absorbs all remaining
        // vertical space after the compact-content siblings above take
        // exactly what they need.
        SystemDrawerStats {
            Layout.fillWidth: true
            Layout.fillHeight: true
            uiScale: root.uiScale
        }
    }

    Loader {
        anchors.fill: parent
        active: root.settingsOpen
        visible: active
        sourceComponent: Component {
            Settings {
                uiScale: root.uiScale
                embeddedInDrawer: true
                onCloseRequested: root.settingsOpen = false
            }
        }
    }
}