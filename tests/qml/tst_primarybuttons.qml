// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

import Connman 0.2

// The main action of a page is a primary button
TestCase {
    id: testCase
    name: "PrimaryButtons"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    QtObject {
        id: fakeService
        property string name: "Test network"
        property int securityType: NetworkService.SecurityPSK
        property bool connecting: false
        property bool connected: false
        property string passphrase: ""
        property string identity: ""
        property bool autoConnect: false
        signal connectRequestFailed(string error)
        function requestConnect() {
        }
    }

    function findText(item, text) {
        if (item.visible && item.text === text) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findText(item.children[i], text)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_wifiConnect() {
        let window = createTemporaryObject(windowComponent, testCase,
                                           { width: testCase.width, height: testCase.height, visible: true })
        let page = window.pageStack.push(Qt.resolvedUrl("../../src/plugins/wifi/WifiSettings.qml"),
                                         { modelData: fakeService })
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        let button = findText(page, "Connect")
        verify(button !== null, "no Connect button")
        verify(button.primary)
    }
}
