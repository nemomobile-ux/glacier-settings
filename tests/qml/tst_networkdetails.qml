import QtQuick
import QtTest

import Nemo
import Nemo.Controls

// The Wi-Fi and Ethernet details pages show their settings as a table: the values start at one x, the rows have space
// between them, and "Network info" is a heading.
TestCase {
    id: testCase
    name: "NetworkDetails"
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

    // A Connman NetworkService with the signal of a failed connect request
    Component {
        id: serviceComponent
        QtObject {
            property string name: "Test network"
            property string state: "online"
            property var ipv4: ({
                Method: "dhcp", Address: "192.168.1.2", Netmask: "255.255.255.0", Gateway: "192.168.1.1"
            })
            signal connectRequestFailed(string error)
        }
    }

    function findItems(item, accept, found) {
        if (accept(item)) {
            found.push(item)
        }
        for (let i = 0; i < item.children.length; ++i) {
            findItems(item.children[i], accept, found)
        }
        return found
    }

    function isType(item, type) {
        return String(item).indexOf(type + "_") === 0 || String(item).indexOf(type + "(") === 0
    }

    // The ButtonRow and the text fields, from top to bottom
    function valueItems(page) {
        let items = findItems(page, function(item) {
            return isType(item, "ButtonRow") || isType(item, "TextField")
        }, [])
        items.sort(function(a, b) { return a.mapToItem(page, 0, 0).y - b.mapToItem(page, 0, 0).y })
        verify(items.length === 4, "expected a ButtonRow and three text fields, found " + items.length)
        return items
    }

    function showPage(source, service) {
        let window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        let page = window.pageStack.push(Qt.resolvedUrl("../../src/plugins/" + source),
            { modelData: service || fakeService })
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
        return page
    }

    function test_values_data() {
        return [
            { tag: "wifi", page: "wifi/WifiStatus.qml" },
            { tag: "ethernet", page: "ethernet/EthernetSettings.qml" }
        ]
    }

    function test_values(data) {
        let page = showPage(data.page)
        let items = valueItems(page)
        let left = items[0].mapToItem(page, 0, 0).x
        for (let i = 1; i < items.length; ++i) {
            compare(items[i].mapToItem(page, 0, 0).x, left, "value " + i + " starts at another x")
            let gap = items[i].mapToItem(page, 0, 0).y - items[i - 1].mapToItem(page, 0, items[i - 1].height).y
            verify(gap >= Math.floor(Theme.itemSpacingSmall), "value " + i + " has " + gap + " px above it")
        }
    }

    function test_network_info_heading() {
        let page = showPage("wifi/WifiStatus.qml")
        let headings = findItems(page, function(item) { return item.text === "Network info" }, [])
        compare(headings.length, 1)
        verify(headings[0].font.bold, "Network info is not a heading")
        let firstField = valueItems(page)[1]
        verify(headings[0].mapToItem(page, 0, headings[0].height).y < firstField.mapToItem(page, 0, 0).y)
    }

    // The status page listens to the failed connect requests of its service without the Qt 5 handler syntax
    function test_connect_request_failed() {
        failOnWarning(/Connections/)
        let service = createTemporaryObject(serviceComponent, testCase)
        showPage("wifi/WifiStatus.qml", service)
        service.connectRequestFailed("Operation aborted")
    }
}
