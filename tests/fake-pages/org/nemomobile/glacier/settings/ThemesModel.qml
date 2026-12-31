// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

ListModel {
    // Not the theme in use: the page must not load another theme
    ListElement { name: "nemo"; path: "/nonexistent/nemo.json" }

    function getPath(index) {
        return get(index).path
    }
}
