// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Without dconf: a test must not change the settings of the machine
QtObject {
    property string key
    property var defaultValue
    property var value: defaultValue
}
