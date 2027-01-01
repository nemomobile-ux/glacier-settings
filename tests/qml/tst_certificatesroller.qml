// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo
import Nemo.Controls

// The bundle roller of the Certificates page shows its items and changes the bundle
TestCase {
    id: testCase
    name: "CertificatesRoller"
    when: windowShown
    visible: true
    width: 720
    height: 1440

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

    function findRoller(item) {
        if (item.hasOwnProperty("activated") && item.hasOwnProperty("highlightedIndex")) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findRoller(item.children[i])
            if (found) {
                return found
            }
        }
        return null
    }

    function test_chooseBundle() {
        var window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        var page = window.pageStack.push(Qt.resolvedUrl("../../src/plugins/certificates/certificates.qml"))
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)

        var roller = findRoller(page)
        verify(roller, "no roller")
        var tls = findVisibleText(roller, "TLS")
        verify(tls, "the roller shows no bundle")
        mouseClick(tls)
        tryCompare(roller, "activated", true)
        var email = null
        tryVerify(function() { email = findVisibleText(roller, "Email"); return email !== null }, 2000)
        wait(300)
        mouseClick(email)
        tryCompare(roller, "activated", false)
        compare(roller.currentIndex, 1)
    }
}
