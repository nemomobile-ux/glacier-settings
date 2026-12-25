import QtQuick
import QtTest

import Nemo
import Nemo.Controls

import org.nemomobile.devicelock 1.0

// The device lock page with a fake nemo-devicelock daemon (tests/fake-devicelock): a first security code can be
// set on a device without one, and a set code can be changed.
TestCase {
    id: testCase
    name: "DeviceLockPage"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    property var window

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

    function openPage(code) {
        DeviceLockBackend.reset(code)
        window = createTemporaryObject(windowComponent, testCase)
        window.width = testCase.width
        window.height = testCase.height
        window.visible = true
        // The plugin pages use the id "main" of the glacier-settings window for the page stack
        window.pageStack.push(Qt.resolvedUrl("../../src/plugins/devicelock/devicelock.qml"))
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(window.contentItem)
    }

    function click(text) {
        let item = null
        tryVerify(function() {
            item = findVisibleText(window.pageStack.currentItem, text)
            return item !== null && item.enabled
        }, 3000, "no enabled \"" + text + "\"")
        mouseClick(item)
    }

    // Codes with different digits: after the first digit the code field could match the text of a key
    function enterCode(code) {
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        for (let i = 0; i < code.length; ++i) {
            click(code[i])
        }
        click("OK")
    }

    function waitForTitle(title) {
        // The title is in the header of the window, not in the page
        tryVerify(function() {
            return window.pageStack.depth > 1 && findVisibleText(window.contentItem, title) !== null
        }, 3000, "no title \"" + title + "\"")
    }

    function test_setFirstCode() {
        openPage("")
        let page = window.pageStack.currentItem
        compare(findVisibleText(page, "Lock is not available"), null, "the page hides its settings without a code")
        verify(findVisibleText(page, "Set security code").primary)
        click("Set security code")
        waitForTitle("Enter new security code")
        compare(DeviceLockBackend.calls[0], "change")
        enterCode("12345")
        waitForTitle("Repeat new security code")
        enterCode("12345")
        tryCompare(DeviceLockBackend, "code", "12345")
        tryVerify(function() { return window.pageStack.currentItem === page }, 3000, "the code pad is still open")
        verify(findVisibleText(page, "Change security code") !== null)
        verify(findVisibleText(page, "Auto lock device") !== null)
    }

    function test_changeCode() {
        openPage("13579")
        click("Change security code")
        waitForTitle("Enter current security code")
        enterCode("13579")
        waitForTitle("Enter new security code")
        enterCode("24680")
        waitForTitle("Repeat new security code")
        enterCode("24680")
        tryCompare(DeviceLockBackend, "code", "24680")
        tryVerify(function() { return window.pageStack.depth === 1 }, 3000)
    }

    function test_backCancelsChange() {
        openPage("")
        click("Set security code")
        waitForTitle("Enter new security code")
        window.pageStack.pop()
        tryVerify(function() { return window.pageStack.depth === 1 }, 3000)
        tryVerify(function() { return DeviceLockBackend.calls.indexOf("cancel") >= 0 }, 3000)
        compare(DeviceLockBackend.state, "idle")
    }
}
