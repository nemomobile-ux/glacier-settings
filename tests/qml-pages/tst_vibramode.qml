// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// A vibration mode chosen in the roller of the Sounds page goes to the profile
TestCase {
    id: testCase
    name: "VibraMode"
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

    function test_choose() {
        const page = showPage(Qt.resolvedUrl("../../src/plugins/sounds/sounds.qml"))
        // The ProfileControl of the page, a child of Page.__content
        let profile = null
        for (let i = 0; i < page.__content.length; ++i) {
            if (page.__content[i].vibraMode !== undefined) {
                profile = page.__content[i]
            }
        }
        verify(profile !== null)
        compare(profile.vibraMode, 0)

        const rollers = findItems(page, function(item) {
            return item.activated !== undefined && item.label === "Vibrations mode"
        }, [])
        compare(rollers.length, 1)
        const roller = rollers[0]
        roller.activated = true
        tryVerify(function() { return !roller.children.some(function(child) { return child.moving }) }, 2000)
        wait(300)

        const texts = findItems(roller, function(item) { return item.text === "Normal" && item.visible }, [])
        compare(texts.length, 1)
        mouseClick(texts[0])
        tryCompare(roller, "activated", false)
        compare(roller.currentIndex, 2)
        compare(profile.vibraMode, 2, "the chosen mode is not saved")
    }
}
