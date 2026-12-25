// SPDX-License-Identifier: LGPL-2.0-or-later
import QtQuick

ListModel {
    ListElement { name: "Europe/Prague" }
    ListElement { name: "Europe/Vienna" }

    function search(text) {
    }

    function indexOf(zone) {
        for (let i = 0; i < count; ++i) {
            if (get(i).name === zone) {
                return i
            }
        }
        return -1
    }
}
