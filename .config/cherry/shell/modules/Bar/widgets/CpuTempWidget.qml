import QtQuick
import qs.core
import qs.services

BarWidget {
    id: root

    useGradient: true
    spacing: 6

    readonly property int tempValue: parseInt(SystemStatsService.cpuTempText) || 0
    readonly property bool isCritical: tempValue >= 85
    readonly property bool isWarning: tempValue >= 70 && tempValue < 85
    readonly property color statusColor: isCritical ? Theme.color1 : (isWarning ? Theme.color3 : Theme.foreground)

    LucideIcon {
        anchors.verticalCenter: parent.verticalCenter
        icon: "thermometer"
        size: root.iconSize
        color: root.statusColor

        Behavior on color {
            AnimColor {
                type: Anim.FastEffects
            }
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: SystemStatsService.cpuTempText
        color: root.statusColor
        font.family: Theme.fontName
        font.pixelSize: root.fontSize
        font.bold: root.isCritical

        Behavior on color {
            AnimColor {
                type: Anim.FastEffects
            }
        }
    }

    HoverHandler {
        id: hover
        parent: root
        cursorShape: Qt.PointingHandCursor
    }

    BarTooltip {
        showPopup: hover.hovered
        targetItem: root
        text: {
            const cpuLine = `CPU: ${SystemStatsService.cpuTempText} (${Math.round(SystemStatsService.cpuUsage * 100)}%)`;
            const weatherLine = WeatherService.ready
                ? `${WeatherService.city}: ${Math.round(WeatherService.temperature)}°C • ${WeatherService.description}`
                : `${WeatherService.city}: Loading...`;
            return `${cpuLine}\n${weatherLine}`;
        }
    }
}
