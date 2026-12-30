// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The pages and buttons use the current Connman types: the deprecated TechnologyModel and NetworkManagerFactory
// write a warning into the journal each time one is created
TestCase {
    id: testCase
    name: "ConnmanTypes"
    when: windowShown

    function init() {
        failOnWarning(/is deprecated/)
    }

    function test_create_data() {
        return [
            { tag: "wifi", source: "../../src/plugins/wifi/wifi.qml" },
            { tag: "wifi settings", source: "../../src/plugins/wifi/WifiSettings.qml" },
            { tag: "wifi status", source: "../../src/plugins/wifi/WifiStatus.qml" },
            { tag: "ethernet", source: "../../src/plugins/ethernet/ethernet.qml" },
            { tag: "wifi button", source: "../../src/qml/components/WifiButton.qml" },
            { tag: "airplane button", source: "../../src/qml/components/AiroplaneButton.qml" }
        ]
    }

    function test_create(data) {
        const component = Qt.createComponent(Qt.resolvedUrl(data.source))
        compare(component.status, Component.Ready, component.errorString())
        const object = createTemporaryObject(component, testCase)
        verify(object)
    }
}
