// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The sleep timeout roller of the Display page shows the timeout of mce from the start
TestCase {
    id: testCase
    name: "SleepTimeout"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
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

    function test_onLoad() {
        const page = showPage(Qt.resolvedUrl("../../src/plugins/display/display.qml"))
        // The fake DisplaySettings starts with 15 s and never changes it, like mce with the default value
        const rollers = findItems(page, function(item) {
            return item.activated !== undefined && item.label === "Display sleep timeout"
        }, [])
        compare(rollers.length, 1)
        compare(rollers[0].currentIndex, 0, "the roller does not show 15 sec")
    }
}
