// SPDX-License-Identifier: LGPL-2.0-or-later
pragma Singleton
import QtQuick

// VpnModel of Connman: the manager keeps the properties of the last created connection instead of calling connman-vpn
QtObject {
    property QtObject vpnManager: QtObject {
        property var created: null

        function connection(path) {
            return null
        }

        function createConnection(properties) {
            created = properties
        }

        function modifyConnection(path, properties) {
        }
    }
}
