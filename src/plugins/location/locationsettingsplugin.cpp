/*
 * Copyright (C) 2022 Chupligin Sergey <neochapay@gmail.com>
 *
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

#include "locationsettingsplugin.h"

#include "locationclient.h"

#include <QFile>
#include <QtQml>

LocationSettingsPlugin::LocationSettingsPlugin(QObject* parent)
{
    /* Direct D-Bus client for the locationd system service */
    qmlRegisterType<LocationClient>("org.nemomobile.glacier.settings.location", 1, 0, "LocationClient");
}

bool LocationSettingsPlugin::enabled()
{
    return QFile::exists(QStringLiteral("/var/lib/location/location.conf"));
}
