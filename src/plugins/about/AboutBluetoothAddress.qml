/*
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */
import QtQuick

import Nemo
import Nemo.Controls

import org.kde.bluezqt 1.0 as BluezQt

Column {
    id: bluetoothAddress

    property string address: BluezQt.Manager.adapters.length > 0 ? BluezQt.Manager.adapters[0].address : ""

    spacing: Theme.itemSpacingExtraSmall

    Label {
        width: parent.width
        text: qsTr("Bluetooth address")
        wrapMode: Text.WordWrap
        font.pixelSize: Theme.fontSizeSmall
        font.bold: true
    }

    Label {
        width: parent.width
        text: bluetoothAddress.address
    }
}
