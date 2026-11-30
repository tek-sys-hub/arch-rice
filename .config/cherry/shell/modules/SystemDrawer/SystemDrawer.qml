import QtQuick
import qs.core
import qs.services

BaseDrawer {
    id: root
    z: 10
    sidePanelMode: true
    edge: Qt.LeftEdge
    screenOffset: Theme.scaledBarHeight(root.screen)
    preload: true
    asynchronousLoad: false
    property bool settingsOpen: false
    openedRequest: ShellState.systemDrawerOpened
    minPanelWidth: (settingsOpen ? 760 : 450) * Theme.scaleFor(root.screen)
    onCloseRequest: ShellState.systemDrawerOpened = false
    onOpenedChanged: {
        if (opened)
            UpdateService.loadCached()
        else
            settingsOpen = false
    }

    contentComponent: Component {
        SystemDrawerContent {
            settingsOpen: root.settingsOpen
            onSettingsOpenChanged: root.settingsOpen = settingsOpen
        }
    }
}
