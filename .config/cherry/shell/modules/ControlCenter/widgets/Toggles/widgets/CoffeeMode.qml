import QtQuick

import qs.core
import qs.services

ControlButton {
    iconText: "coffee"
    isActive: CoffeeService.enabled
    subtitle: isActive ? "Staying awake" : "Auto sleep"
    title: "Coffee Mode"

    onClicked: CoffeeService.toggle()
}

