import QtQuick
import QtTest

import Nemo
import Nemo.Controls

// The Location page switches location also for other position sources; without a satellite source it hides only
// the satellite chart.
TestCase {
    id: testCase
    name: "LocationPage"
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

    function test_noSatelliteChart() {
        var window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        var page = window.pageStack.push(Qt.resolvedUrl("../../src/plugins/location/location.qml"))
        verify(page, "the page does not load")
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
        verify(findVisibleText(page, "Enable location") !== null, "the location switch is hidden")
        // "100" is the top of the signal scale of the satellite chart
        tryVerify(function() { return findVisibleText(page, "100") === null }, 5000, "the satellite chart is shown")
    }
}
