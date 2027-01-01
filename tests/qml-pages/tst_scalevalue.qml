// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The scaling slider of the Display page shows its value like the other sliders; dconf keeps the factor
TestCase {
    id: testCase
    name: "ScaleValue"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    // Items and the plain objects (resources) of the page
    function findItem(item, accept) {
        if (accept(item)) {
            return item
        }
        const objects = item.resources !== undefined ? item.resources : []
        for (let i = 0; i < objects.length; ++i) {
            if (accept(objects[i])) {
                return objects[i]
            }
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

    function test_scale_value() {
        const page = showPage(Qt.resolvedUrl("../../src/plugins/display/display.qml"))
        const config = findItem(page, function(item) { return item.key === "/nemo/apps/libglacier/dpScaleFactor" })
        verify(config !== null, "no dpScaleFactor")
        config.value = 1.4

        // The slider under the "Scaling" label
        const label = findItem(page, function(item) { return item.text === "Scaling" })
        verify(label !== null, "no Scaling label")
        const rows = label.parent.children
        let scaleSlider = null
        for (let i = 0; i < rows.length - 1; ++i) {
            if (rows[i] === label) {
                scaleSlider = rows[i + 1]
            }
        }
        verify(scaleSlider !== null && scaleSlider.handle !== undefined, "no slider under the Scaling label")

        const valueText = findItem(scaleSlider.handle, function(item) { return item.text !== undefined })
        verify(valueText !== null, "no value text in the handle")
        verify(valueText.visible, "the value is hidden")
        compare(valueText.text, "140")

        // A tap on the handle: dconf gets the factor, not the percent
        mouseClick(scaleSlider.handle)
        compare(config.value, scaleSlider.value / 100)
        verify(config.value >= 0.5 && config.value <= 2, "not a factor: " + config.value)
    }
}
