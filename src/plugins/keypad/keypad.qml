/*
 * Copyright (C) 2026 Chupligin Sergey <neochapay@gmail.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */
import QtQuick

import Nemo
import Nemo.Controls

import org.nemomobile.systemsettings 1.0

import Glacier.Controls.Settings 1.0

Page {
    id: keypadPage

    headerTools: HeaderToolsLayout {
        showBackButton: true
        title: qsTr("Keypad")
    }

    KeypadSettings {
        id: keypadSettings
    }

    Label {
        visible: !keypadSettings.populated
        text: qsTr("Keypad settings unavailable")
        anchors.centerIn: parent
    }

    SettingsColumn {
        spacing: Theme.itemSpacingLarge
        visible: keypadSettings.populated

        CheckDelegate {
            id: backlightCheckBox
            width: parent.width
            checked: keypadSettings.backlightEnabled
            text: qsTr("Keypad backlight")

            onClicked: {
                keypadSettings.backlightEnabled = backlightCheckBox.checked
            }
        }

        CheckDelegate {
            id: autoBrightnessCheckBox
            width: parent.width
            checked: keypadSettings.backlightAutoBrightnessEnabled
            text: qsTr("Automatic backlight brightness")

            onClicked: {
                keypadSettings.backlightAutoBrightnessEnabled = autoBrightnessCheckBox.checked
            }
        }
    }
}
