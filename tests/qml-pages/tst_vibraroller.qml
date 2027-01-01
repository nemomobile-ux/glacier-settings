// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo.Controls

// The vibration mode roller of the Sounds page is bold only when open, like the rollers of the other pages
TestCase {
    id: testCase
    name: "VibraRoller"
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

    function boldTexts(roller) {
        return findItems(roller, function(item) {
            return item.font !== undefined && item.font.bold && item.visible
        }, [])
    }

    function test_bold() {
        const page = showPage(Qt.resolvedUrl("../../src/plugins/sounds/sounds.qml"))
        const rollers = findItems(page, function(item) {
            return item.activated !== undefined && item.label === "Vibrations mode"
        }, [])
        compare(rollers.length, 1)
        const roller = rollers[0]

        compare(boldTexts(roller).length, 0, "bold text in the closed roller")

        roller.activated = true
        const bold = boldTexts(roller)
        compare(bold.length, 1)
        compare(bold[0].text, "Always")
    }
}
