// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

import Connman 0.2

// A new VPN saved with the preselected type, protocol and device type
TestCase {
    id: testCase
    name: "VpnEditor"
    when: windowShown
    width: 720
    height: 1440

    // The page is created in this context: main of glacier-settings.qml and pageStack of Nemo.Controls
    property var main: null
    property var pageStack: null

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    function findVisibleField(item, placeholder) {
        if (!item.visible) {
            return null
        }
        if (item.placeholderText === placeholder) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findVisibleField(item.children[i], placeholder)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_saveNewOpenVpn() {
        failOnWarning(/TypeError/)
        VpnModel.vpnManager.created = null
        var window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        main = window
        pageStack = window.pageStack
        var component = Qt.createComponent(Qt.resolvedUrl("../../src/plugins/vpn/VpnEditor.qml"))
        compare(component.status, Component.Ready, component.errorString())
        var page = window.pageStack.push(component.createObject(null))
        tryVerify(function() { return !window.pageStack.busy }, 5000)

        compare(findVisibleField(page, "Username"), null, "OpenVPN shows the user name field of L2TP/PPTP/VPNC")
        findVisibleField(page, "Host").text = "vpn.example.org"
        page.saveConnection()

        var created = VpnModel.vpnManager.created
        verify(created, "no connection created")
        compare(created["Type"], "openvpn")
        compare(created["Provider"]["OpenVPN.Proto"], "udp")
        compare(created["Provider"]["DeviceType"], "tun")
        main = null
        pageStack = null
    }
}
