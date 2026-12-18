/*
 * Copyright (C) 2021-2026 Chupligin Sergey <neochapay@gmail.com>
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

#include "timezonesmodel.h"

#include <algorithm>

TimeZonesModel::TimeZonesModel(QObject* parent)
    : QAbstractListModel(parent)
{
    m_tzInfo = new TimeZoneInfo();

    m_roleNames << "name";
    m_roleNames << "area";
    m_roleNames << "city";
    m_roleNames << "countryCode";
    m_roleNames << "countryName";
    m_roleNames << "comments";
    m_roleNames << "offset";

    for (const QString& role : m_roleNames) {
        m_hash.insert(Qt::UserRole + m_hash.count(), role.toLatin1());
    }

    m_allZones = m_tzInfo->systemTimeZones();
    // The system list is sorted by country code, which is not shown
    std::sort(m_allZones.begin(), m_allZones.end(), [](const TimeZoneInfo& first, const TimeZoneInfo& second) {
        return first.name() < second.name();
    });
    m_zones = m_allZones;
}

TimeZonesModel::~TimeZonesModel()
{
    delete m_tzInfo;
}

int TimeZonesModel::rowCount(const QModelIndex& parent) const
{
    Q_UNUSED(parent)
    return m_zones.count();
}

QVariant TimeZonesModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid())
        return QVariant();

    if (index.row() >= m_zones.count()) {
        return QVariant();
    }

    const TimeZoneInfo& item = m_zones.at(index.row());

    if (role == Qt::UserRole) {
        return item.name();
    } else if (role == Qt::UserRole + 1) {
        return item.area();
    } else if (role == Qt::UserRole + 2) {
        return item.city();
    } else if (role == Qt::UserRole + 3) {
        return item.countryCode();
    } else if (role == Qt::UserRole + 4) {
        return item.countryName();
    } else if (role == Qt::UserRole + 5) {
        return item.comments();
    } else if (role == Qt::UserRole + 6) {
        return item.offset();
    }
    return QVariant();
}

void TimeZonesModel::search(const QString& searchString)
{
    beginResetModel();
    if (searchString.isEmpty()) {
        m_zones = m_allZones;
    } else {
        m_zones.clear();
        for (const TimeZoneInfo& zone : m_allZones) {
            const QString zoneName = zone.name();
            if (zoneName.contains(searchString, Qt::CaseInsensitive)) {
                m_zones.append(zone);
            }
        }
    }
    endResetModel();
}

int TimeZonesModel::indexOf(const QString& zoneName) const
{
    for (int i = 0; i < m_zones.count(); ++i) {
        if (m_zones.at(i).name() == zoneName) {
            return i;
        }
    }
    return -1;
}
