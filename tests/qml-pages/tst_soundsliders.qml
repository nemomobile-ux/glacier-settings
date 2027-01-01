// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// Every slider of the Sounds page shows its value, not only the ringer volume
TestCase {
    id: testCase
    name: "SoundSliders"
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

    function test_values() {
        const page = showPage(Qt.resolvedUrl("../../src/plugins/sounds/sounds.qml"))
        const sliders = findItems(page, function(item) { return item.handle !== undefined && item.stepSize !== undefined },
                                  [])
        compare(sliders.length, 4)
        for (let i = 0; i < sliders.length; ++i) {
            const texts = findItems(sliders[i].handle, function(item) { return item.text !== undefined }, [])
            compare(texts.length, 1)
            verify(texts[0].visible, "slider " + i + " hides its value")
            compare(texts[0].text, String(sliders[i].value))
        }
    }
}
