// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick
import QtTest

import Nemo

// A choice closes or replaces the page it was made on, so Back returns to where the user came from. The main window
// with fake plugins (tests/fake-navigation).
TestCase {
    id: testCase
    name: "Navigation"
    when: windowShown

    // Later children first: they are on top, as the main menu over the grid of the first page in portrait
    function findItem(parent, label) {
        if (parent.visible && parent.width > 0 && parent.label === label) {
            return parent
        }
        for (let i = parent.children.length - 1; i >= 0; --i) {
            let found = findItem(parent.children[i], label)
            if (found) {
                return found
            }
        }
        return null
    }

    function click(window, label) {
        let item = null
        tryVerify(function() {
            item = findItem(window.contentItem, label)
            return item !== null
        }, 5000, "no visible item " + label)
        mouseClick(item)
        tryCompare(window.pageStack, "busy", false)
    }

    // Landscape: the About page opens beside the main menu
    function createWindow(width, height) {
        let component = Qt.createComponent(Qt.resolvedUrl("../../src/qml/glacier-settings.qml"))
        verify(component.status === Component.Ready, component.errorString())
        let window = component.createObject(null, { width: width, height: height, visible: true })
        verify(window !== null)
        tryVerify(function() { return window.pageStack.depth === (width > height ? 2 : 1) && !window.pageStack.busy },
                  5000)
        return window
    }

    // Beside the main menu a chosen plugin page takes the place of the open one
    function test_mainMenu() {
        let window = createWindow(1000, 500)
        let firstPage = window.pageStack.get(0)
        click(window, "First")
        compare(window.pageStack.depth, 2)
        click(window, "Second")
        compare(window.pageStack.depth, 2)
        compare(window.pageStack.get(0), firstPage)
        window.destroy()
    }

    // The control center of glacier-home opens pages over D-Bus
    function test_openSettingsPage() {
        let window = createWindow(1000, 500)
        window.openSettingsPage("first", "")
        tryCompare(window.pageStack, "busy", false)
        window.openSettingsPage("second", "")
        tryCompare(window.pageStack, "busy", false)
        compare(window.pageStack.depth, 2)
        window.destroy()
    }

    // In portrait the main menu is the first page; a plugin page goes on top of it
    function test_mainMenuPortrait() {
        let window = createWindow(500, 1000)
        click(window, "First")
        compare(window.pageStack.depth, 2)
        window.destroy()
    }

    function test_vpnCreateManually() {
        let window = createWindow(500, 1000)
        window.push(Qt.resolvedUrl("../../src/plugins/vpn/AddVpnPage.qml"))
        tryCompare(window.pageStack, "busy", false)
        compare(window.pageStack.depth, 2)
        click(window, "Create manually")
        compare(window.pageStack.depth, 2)
        verify(window.pageStack.currentItem.hasOwnProperty("connectionPath"), "the VPN editor is open")
        window.destroy()
    }

    function test_timezoneChoice() {
        let window = createWindow(500, 1000)
        window.push(Qt.resolvedUrl("../../src/plugins/datetime/SetupTimezone.qml"))
        tryCompare(window.pageStack, "busy", false)
        compare(window.pageStack.depth, 2)
        click(window, "Europe/Prague")
        tryCompare(window.pageStack, "depth", 1)
        window.destroy()
    }

    function findImage(parent, source) {
        if (parent.source !== undefined && parent.source.toString().startsWith(source)) {
            return parent
        }
        for (let i = 0; i < parent.children.length; ++i) {
            let found = findImage(parent.children[i], source)
            if (found) {
                return found
            }
        }
        return null
    }

    // The search icon is a white theme icon: it asks for the text color, so it shows in a light theme
    function test_timezoneSearchIcon() {
        let window = createWindow(500, 1000)
        window.push(Qt.resolvedUrl("../../src/plugins/datetime/SetupTimezone.qml"))
        tryCompare(window.pageStack, "busy", false)
        let icon = findImage(window.pageStack.currentItem, "image://theme/search")
        verify(icon, "the time zone page shows a search icon")
        compare(icon.source.toString(), "image://theme/search?" + Theme.textColor)
        window.destroy()
    }
}
