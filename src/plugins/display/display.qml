/*
 * Copyright (C) 2017-2022 Chupligin Sergey <neochapay@gmail.com>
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
import QtQuick 2.6
import QtQuick.Window 2.1
import Nemo
import Nemo.Controls

import org.nemomobile.systemsettings 1.0
import org.nemomobile.glacier.settings 1.0

import Nemo.Configuration 1.0

import Glacier.Controls.Settings 1.0

Page {
    id: displaySettingsPage

    headerTools: HeaderToolsLayout { showBackButton: true; title: qsTr("Display")}

    ConfigurationValue {
        id: dpScaleFactor
        key: "/nemo/apps/libglacier/dpScaleFactor"
        defaultValue: "1"
    }

    function showDimTimeout() {
        for(var i=0; i < dimTimeoutModel.count; i++) {
            if(dimTimeoutModel.get(i).value === displaySettings.dimTimeout) {
                dsisplaySleepRoller.currentIndex = i
            }
        }
    }

    DisplaySettings{
        id: displaySettings

        onDimTimeoutChanged: displaySettingsPage.showDimTimeout()
    }

    ScrollDecorator{
        id: displayScroolDecorator
        flickable: displaySettingsFlicable
    }

    ThemesModel{
        id: themesModel
    }

    ListModel{
        id: orientationModel
        ListElement{
            name: qsTr("Dynamic")
            value: "dynamic"
        }
        ListElement{
            name: qsTr("Portrait")
            value: "portrait"
        }
        ListElement{
            name: qsTr("Landscape")
            value: "landscape"
        }
    }

    ListModel {
        id: dimTimeoutModel
        ListElement {
            name: qsTr("15 sec")
            value: 15
        }
        ListElement {
            name: qsTr("30 sec")
            value: 30
        }
        ListElement {
            name: qsTr("1 min")
            value: 60
        }
        ListElement {
            name: qsTr("2 min")
            value: 120
        }
        ListElement {
            name: qsTr("5 min")
            value: 300
        }
        ListElement {
            name: qsTr("10 min")
            value: 600
        }
    }

    Flickable{
        id: displaySettingsFlicable
        anchors.fill: parent
        contentHeight: displaySettingsColumn.height + Theme.itemSpacingLarge*4

        SettingsColumn{
            id: displaySettingsColumn
            spacing: Theme.itemSpacingLarge

            Label{
                id: brightnessLabel
                text: qsTr("Brightness");
            }

            CheckDelegate {
                id: autoBrightnessCheck
                width: parent.width
                text: qsTr("Auto brightness");
                checked: displaySettings.autoBrightnessEnabled
                onClicked: displaySettings.autoBrightnessEnabled = checked
            }


            Slider{
                id: brightnessSlider
                width: parent.width
                visible: ! displaySettings.autoBrightnessEnabled

                from: 0
                to: displaySettings.maximumBrightness

                value: displaySettings.brightness

                stepSize: 1
                onValueChanged: {
                    displaySettings.brightness = value
                }
                enabled: !displaySettings.autoBrightnessEnabled
            }

            GlacierRoller {
                id: dsisplaySleepRoller
                width: parent.width

                clip: true
                model: dimTimeoutModel
                label: qsTr("Display sleep timeout")

                delegate: GlacierRollerItem{
                    Text{
                        height: dsisplaySleepRoller.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (dsisplaySleepRoller.activated && dsisplaySleepRoller.currentIndex === index)
                    }
                }

                onSelect: {
                    displaySettings.dimTimeout = dimTimeoutModel.get(currentItem).value
                }

                // No dimTimeoutChanged comes when mce has the default value
                Component.onCompleted: displaySettingsPage.showDimTimeout()
            }


            GlacierRoller {
                id: orientationLockRoller
                width: parent.width

                clip: true
                model: orientationModel
                label: qsTr("Orientation")

                delegate: GlacierRollerItem{
                    Text{
                        height: orientationLockRoller.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (orientationLockRoller.activated && orientationLockRoller.currentIndex === index)
                    }

                    Component.onCompleted: {
                        if(value === displaySettings.orientationLock) {
                            orientationLockRoller.currentIndex =  index
                        }
                    }
                }

                onCurrentIndexChanged: {
                    displaySettings.orientationLock = orientationModel.get(orientationLockRoller.currentIndex).value
                }
            }

            GlacierRoller {
                id: themeRoller
                width: parent.width

                clip: true
                model: themesModel
                label: qsTr("Theme")

                delegate: GlacierRollerItem{
                    Text{
                        height: themeRoller.itemHeight
                        verticalAlignment: Text.AlignVCenter
                        text: name
                        color: Theme.textColor
                        font.pixelSize: Theme.fontSizeMedium
                        font.bold: (themeRoller.activated && path === Theme.themePath)
                    }

                    Component.onCompleted: {
                        if(path === Theme.themePath) {
                            themeRoller.currentIndex =  index
                        }
                    }
                }

                Component.onCompleted: {
                    for (var index = 0; index < themesModel.rowCount(); index++) {
                        var path = themesModel.getPath(index)
                        if (path === Theme.themePath) {
                            themeRoller.currentIndex =  index
                        }
                    }
                }

                onCurrentIndexChanged: {
                    //displaySettings.orientationLock = orientationModel.get(orientationLockRoller.currentIndex).name.toLowerCase()
                    Theme.loadTheme(themesModel.getPath(currentIndex))
                }
            }

            Label{
                id: scaleLabel
                text: qsTr("Scaling");
            }

            // In percent: the handle shows whole numbers only
            Slider {
                id: scaleSlider
                value: Math.round((dpScaleFactor.value == 0 ? Theme.dpScaleFactor : dpScaleFactor.value) * 100)
                from: 50
                to: 200
                stepSize: 10
                showValue: true
                width: parent.width

                onPressedChanged: {
                    if (!pressed) {
                        dpScaleFactor.value = value / 100
                    }
                }
            }
        }
    }
}

