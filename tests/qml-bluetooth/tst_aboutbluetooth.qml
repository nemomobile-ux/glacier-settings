import QtQuick
import QtTest

import Nemo
import Nemo.Controls

import org.kde.bluezqt 1.0 as BluezQt

// The About page shows the address of the Bluetooth adapter, and no row without an adapter. BluezQt.Manager comes
// from tests/fake-bluezqt.
TestCase {
    id: testCase
    name: "AboutBluetooth"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    function findVisibleText(item, text) {
        if (!item.visible) {
            return null
        }
        if (item.text === text) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findVisibleText(item.children[i], text)
            if (found) {
                return found
            }
        }
        return null
    }

    function openAboutPage() {
        var window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        var page = window.pageStack.push(Qt.resolvedUrl("../../src/plugins/about/about.qml"))
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
        return page
    }

    function test_adapter() {
        BluezQt.Manager.adapters = [{ address: "00:11:22:33:44:55" }]
        var page = openAboutPage()
        tryVerify(function() { return findVisibleText(page, "00:11:22:33:44:55") !== null }, 2000,
                  "no Bluetooth address row")
        verify(findVisibleText(page, "Bluetooth address") !== null, "no Bluetooth address label")
    }

    function test_noAdapter() {
        BluezQt.Manager.adapters = []
        var page = openAboutPage()
        compare(findVisibleText(page, "Bluetooth address"), null, "a Bluetooth address row without an adapter")
    }
}
