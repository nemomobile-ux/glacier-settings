// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

// One category with two plugins; both open TestPage.qml. A single object as a model gives its properties as roles.
QtObject {
    readonly property string pagePath: String(Qt.resolvedUrl("TestPage.qml")).replace("file://", "")
    property string title: "Test"
    property var items: [
        { title: "First", description: "", icon: "", enabled: true, path: pagePath, id: "first" },
        { title: "Second", description: "", icon: "", enabled: true, path: pagePath, id: "second" }
    ]

    function loadPluginsList() {
    }

    function pluginAvailable(name) {
        return items.some(function(item) { return item.id === name })
    }

    function pluginQmlPath(name) {
        return pluginAvailable(name) ? pagePath : ""
    }
}
