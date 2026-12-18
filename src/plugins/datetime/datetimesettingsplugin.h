/*
 * Copyright (C) 2022-2026 Chupligin Sergey <neochapay@gmail.com>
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

#ifndef DATETIMESETTINGSPLUGIN_H
#define DATETIMESETTINGSPLUGIN_H

#include "glaciersettingsplugin.h"
#include <QDBusPendingCallWatcher>
#include <timed-qt6/interface.h>

class DateTimeSettingsPlugin : public GlacierSettingsPlugin {
    Q_OBJECT
    Q_INTERFACES(GlacierSettingsPlugin)
    Q_PLUGIN_METADATA(IID "Glacier.SettingsPlugin")

public:
    DateTimeSettingsPlugin(QObject* parent = nullptr);
    PluginCategory category() const { return PluginCategory::Personalization; }
    QString id() const { return "datetime"; }
    QString title() const { return tr("Date and time"); }
    QString description() const { return tr("Setup date time and timezone"); }
    QString qmlPath() const { return "/usr/share/glacier-settings/plugins/datetime/datetime.qml"; }
    QString icon() const { return "/usr/share/glacier-settings/plugins/datetime/datetime.svg"; }
    bool enabled() { return m_enabled; };

private slots:
    void onTimedSignal(const Maemo::Timed::WallClock::Info& info, bool time_changed);
    void onWallClockInfoFinished(QDBusPendingCallWatcher* watcher);

private:
    void enable();

    Maemo::Timed::Interface m_timed;
    bool m_enabled;
};

#endif // DATETIMESETTINGSPLUGIN_H
