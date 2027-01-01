// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Without mce
QtObject {
    property bool autoBrightnessEnabled: false
    property int maximumBrightness: 100
    property int brightness: 50
    property int dimTimeout: 15
    property var orientationLock: "dynamic"
}
