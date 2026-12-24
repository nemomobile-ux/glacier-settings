import QtQuick
import QtQuick.Window
import QtTest

import Nemo
import Nemo.Controls

// The plugin icons of the main menu are white SVG files, shown by ListViewItemWithActions as in glacier-settings.qml.
// On a light theme (black text) they must be painted in the text color, or they vanish on the white background.
TestCase {
    id: testCase
    name: "MenuIcon"
    when: windowShown

    property string oldTheme

    Component {
        id: windowComponent
        Window {
            property alias menuItem: menuItem
            width: 360
            height: 100
            color: Theme.backgroundColor
            ListViewItemWithActions {
                id: menuItem
                width: parent.width
                label: "About"
                icon: Qt.resolvedUrl("../../src/plugins/about/about.svg")
            }
        }
    }

    function initTestCase() {
        oldTheme = Theme.themePath
        verify(Theme.loadTheme(Qt.resolvedUrl("data/light-theme.json").toString().replace("file://", "")))
        compare(Theme.textColor, "#000000")
    }

    function cleanupTestCase() {
        Theme.loadTheme(oldTheme)
    }

    function findIcon(item) {
        if (item.source !== undefined && item.source.toString().endsWith("about.svg")) {
            return item
        }
        for (let i = 0; i < item.children.length; ++i) {
            let found = findIcon(item.children[i])
            if (found) {
                return found
            }
        }
        return null
    }

    function test_iconInTextColor() {
        let window = createTemporaryObject(windowComponent, testCase)
        window.visible = true
        let menuItem = window.menuItem
        let icon = null
        tryVerify(function() { icon = findIcon(menuItem); return icon !== null && icon.status === Image.Ready }, 3000)
        waitForRendering(menuItem)
        wait(200)
        let image = grabImage(window.contentItem)
        let area = icon.mapToItem(window.contentItem, 0, 0, icon.width, icon.height)
        let dark = 0
        for (let x = Math.ceil(area.x); x < area.x + area.width; x += 2) {
            for (let y = Math.ceil(area.y); y < area.y + area.height; y += 2) {
                if (image.red(x, y) < 128) {
                    dark++
                }
            }
        }
        verify(dark > 20, "no dark pixels of the icon on the white background of a light theme")
    }
}
