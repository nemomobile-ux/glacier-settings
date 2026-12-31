// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// Without profiled: a test must not change the sounds of the machine
QtObject {
    property int ringerVolume: 80
    property int vibraMode: 0
    property int systemSoundLevel: 1
    property int touchscreenToneLevel: 1
    property int touchscreenVibrationLevel: 1

    property string ringerToneFile: "ring-1.ogg"
    property string messageToneFile: "message.ogg"
    property string chatToneFile: "message.ogg"
    property string mailToneFile: "message.ogg"
    property string internetCallToneFile: "ring-1.ogg"
    property string calendarToneFile: "alarm.ogg"
    property string clockAlarmToneFile: "alarm.ogg"

    property bool ringerToneEnabled: true
    property bool messageToneEnabled: true
    property bool chatToneEnabled: true
    property bool mailToneEnabled: true
    property bool internetCallToneEnabled: true
    property bool calendarToneEnabled: true
    property bool clockAlarmToneEnabled: true
}
