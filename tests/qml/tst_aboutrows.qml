import QtQuick
import QtTest

import Nemo
import Nemo.Controls

// The About page hides a row that has no value instead of showing "n/a" (a VM has no IMEI, no serial number, ...).
TestCase {
    id: testCase
    name: "AboutRows"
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

    function test_noUnavailableRows() {
        var window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        var page = window.pageStack.push(Qt.resolvedUrl("../../src/plugins/about/about.qml"))
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
        compare(findVisibleText(page, "n/a"), null, "a row shows n/a")
    }
}
