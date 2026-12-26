// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Without timed: a test must not change the time zone of the machine
QtObject {
    property bool ready: true
    property string timezone: "Europe/Vienna"
}
