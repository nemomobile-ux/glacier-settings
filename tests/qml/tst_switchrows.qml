// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The switch rows of the plugins are Nemo.Controls CheckDelegates over the whole column, the switch on the right
TestCase {
    id: testCase
    name: "SwitchRows"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    function findItem(item, accept) {
        if (accept(item)) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            const found = findItem(item.children[i], accept)
            if (found) {
                return found
            }
        }
        return null
    }

    function showPage(source) {
        const window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        const page = window.pageStack.push(source)
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
        return page
    }

    function test_rows_data() {
        return [
            { tag: "datetime", page: "datetime/datetime.qml", text: "Automatic time update" },
            { tag: "wifi", page: "wifi/wifi.qml", text: "Enable WiFi" },
            { tag: "keypad", page: "keypad/keypad.qml", text: "Keypad backlight" },
            { tag: "nfc", page: "nfc/nfc.qml", text: "Enable NFC" }
        ]
    }

    function test_rows(data) {
        const page = showPage(Qt.resolvedUrl("../../src/plugins/" + data.page))
        const row = findItem(page, function(item) { return item.text === data.text && item.indicator !== undefined })
        verify(row !== null, "no CheckDelegate " + data.text)
        compare(row.width, row.parent.width)
        compare(row.indicator.x + row.indicator.width, row.width - row.rightPadding)
    }
}
