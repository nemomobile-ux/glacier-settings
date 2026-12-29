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

import Connman 0.2
import Nemo.Dialogs 1.0

import Glacier.Controls.Settings 1.0

Page {
    id: wifiSettingsPage
    property var modelData

    headerTools: HeaderToolsLayout {
        id: header
        showBackButton: true;
        title: qsTr("Connect to")+" "+modelData.name
    }

    TechnologyServiceModel {
        id: networkingModel
        name: "wifi"
        property bool sheetOpened
        property string networkName
    }

    UserAgent {
        id: userAgent
        onUserInputRequested: {
            var view = {
                "fields": []
            };
            for (var key in fields) {
                view.fields.push({
                                     "name": key,
                                     "id": key.toLowerCase(),
                                     "type": fields[key]["Type"],
                                     "requirement": fields[key]["Requirement"]
                                 });
                console.log(key + ":");
                for (var inkey in fields[key]) {
                    console.log("    " + inkey + ": " + fields[key][inkey]);
                }
            }
            userAgent.sendUserReply({"Passphrase": passphraseField.text})
        }

        onErrorReported: {
            console.log("Got error from model: " + error);
            failDialog.subLabelText = error;
            failDialog.open();
        }
    }

    Component.onCompleted: {
        // none - without pass
        // wep | psk - pass
        // ieee8021x - Login pass
        networkingModel.networkName.text = modelData.name;
        if(modelData.securityType === NetworkService.SecurityNone) {
            modelData.requestConnect();
        }
    }

    Column {
        id: connectingIndicator
        anchors.centerIn: parent
        width: parent.width
        spacing: Theme.itemSpacingLarge
        visible: modelData.connecting

        Spinner {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.itemHeightLarge
            height: Theme.itemHeightLarge
            enabled: connectingIndicator.visible
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Connecting") + "..."
        }
    }

    SettingsColumn{
        id: wifiAuthColumn
        spacing: Theme.itemSpacingLarge
        visible: !connectingIndicator.visible

        Label{
            id: identityLabel
            text: qsTr("Login")+":"
            visible: modelData.securityType === NetworkService.SecurityIEEE802
        }

        TextField{
            id: identityField
            text: modelData.identity
            width: parent.width
            visible: modelData.securityType === NetworkService.SecurityIEEE802
        }

        Label{
            id: passphraseLabel
            text: qsTr("Password")+":"
        }

        TextField{
            id: passphraseField
            text: modelData.passphrase
            echoMode: showPassphrase.checked ? TextInput.Normal : TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            rightPadding: showPassphrase.width
            width: parent.width

            NemoIcon{
                id: showPassphrase
                property bool checked: false

                anchors.right: parent.right
                width: parent.height
                height: parent.height
                fillMode: Image.PreserveAspectFit
                source: checked ? "image://theme/eye" : "image://theme/eye-slash"

                MouseArea{
                    anchors.fill: parent
                    onClicked: showPassphrase.checked = !showPassphrase.checked
                }
            }
        }

        CheckDelegate {
            id: autoConnectCheckBox
            width: parent.width
            text: qsTr("Connect automatically")
            checked: true
        }

        Button{
            id: connectButton
            height: Theme.itemHeightSmall
            width: parent.width
            primary: true

            onClicked: {
                modelData.passphrase = passphraseField.text;
                modelData.identity = identityField.text
                modelData.autoConnect = autoConnectCheckBox.checked
                modelData.requestConnect();
            }
            text: qsTr("Connect")
        }
    }

    Connections {
        target: modelData
        function onConnectRequestFailed(error) {
            console.log(error)
            failDialog.subLabelText = error;
            failDialog.open();
        }

        function onConnectedChanged(connected) {
            if(connected) {
                main.pageStack.pop();
            }
        }
    }


    Dialog{
        id: failDialog
        acceptText: qsTr("Ok")
        headingText: qsTr("Connection failed")

        inline: false

        icon: "image://theme/exclamation-triangle"

        onAccepted: {
            failDialog.close();
        }
    }
}
