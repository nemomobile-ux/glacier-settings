import QtQuick
import QtTest

import Nemo
import Nemo.Controls

import Glacier.Controls.Settings 1.0

// The text of a Label + ButtonRow setting starts where the text of a CheckDelegate row starts.
TestCase {
    id: testCase
    name: "RowIndent"
    when: windowShown
    width: 360
    height: 720

    property var fakeService: ({
        name: "Test network",
        state: "online",
        ipv4: { Method: "dhcp", Address: "192.168.1.2", Netmask: "255.255.255.0", Gateway: "192.168.1.1" }
    })

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    Component {
        id: referenceComponent
        Page {
            SettingsColumn {
                CheckDelegate {
                    width: parent.width
                    text: "Reference"
                }
            }
        }
    }

    function findItem(item, accept) {
        if (accept(item)) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findItem(item.children[i], accept)
            if (found) {
                return found
            }
        }
        return null
    }

    function findLabel(page, text) {
        var label = findItem(page, function(item) { return item.text === text && item.lineCount !== undefined })
        verify(label !== null, "no label " + text)
        return label
    }

    function findButtonRow(page) {
        var row = findItem(page, function(item) { return String(item).indexOf("ButtonRow") === 0 })
        verify(row !== null, "no ButtonRow")
        return row
    }

    function leftEdge(item, page) {
        return item.mapToItem(page, 0, 0).x
    }

    function showPage(source, properties) {
        var window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        var page = window.pageStack.push(source, properties)
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
        return page
    }

    function referenceEdge() {
        var page = showPage(referenceComponent)
        return leftEdge(findLabel(page, "Reference"), page)
    }

    function test_rows_data() {
        return [
            { tag: "datetime", page: "datetime/datetime.qml", label: "Time format", service: false, buttonRowBelow: true },
            { tag: "wifi", page: "wifi/WifiStatus.qml", label: "Method", service: true, buttonRowBelow: false },
            { tag: "ethernet", page: "ethernet/EthernetSettings.qml", label: "Method", service: true, buttonRowBelow: false }
        ]
    }

    function test_rows(data) {
        var expected = referenceEdge()
        verify(expected > 0)
        var properties = data.service ? { modelData: fakeService } : {}
        var page = showPage(Qt.resolvedUrl("../../src/plugins/" + data.page), properties)
        compare(leftEdge(findLabel(page, data.label), page), expected)
        if (data.buttonRowBelow) {
            compare(leftEdge(findButtonRow(page), page), expected)
        }
    }

    function test_address_rows_data() {
        return [
            { tag: "wifi", page: "wifi/WifiStatus.qml" },
            { tag: "ethernet", page: "ethernet/EthernetSettings.qml" }
        ]
    }

    function test_address_rows(data) {
        var expected = referenceEdge()
        var page = showPage(Qt.resolvedUrl("../../src/plugins/" + data.page), { modelData: fakeService })
        compare(leftEdge(findLabel(page, "IP address"), page), expected)
        compare(leftEdge(findLabel(page, "Gateway"), page), expected)
    }
}
