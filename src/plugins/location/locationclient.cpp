/*
 * Copyright (C) 2026 Chupligin Sergey <neochapay@gmail.com>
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
 */

#include "locationclient.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMetaType>
#include <QDBusPendingCallWatcher>
#include <QDBusReply>
#include <QFile>

static const char kMasterService[] = "org.freedesktop.Geoclue.Master";
static const char kMasterPath[] = "/org/freedesktop/Geoclue/Master";
static const char kSettingsService[] = "org.nemomobile.location";
static const char kSettingsPath[] = "/org/nemomobile/location/settings";
static const char kSettingsInterface[] = "org.nemomobile.location.Settings";

LocationClient::LocationClient(QObject* parent)
    : QAbstractListModel(parent)
{
    QDBusConnection bus = QDBusConnection::systemBus();

    /* Location settings changes, applied by the daemon */
    bus.connect(kSettingsService, kSettingsPath, kSettingsInterface,
                QStringLiteral("LocationEnabledChanged"), this,
                SLOT(onLocationEnabledChanged(bool)));
    bus.connect(kSettingsService, kSettingsPath, kSettingsInterface,
                QStringLiteral("GpsEnabledChanged"), this,
                SLOT(onGpsEnabledChanged(bool)));
    bus.connect(kSettingsService, kSettingsPath, kSettingsInterface,
                QStringLiteral("MlsEnabledChanged"), this,
                SLOT(onMlsEnabledChanged(bool)));

    querySettings();
}

LocationClient::~LocationClient()
{
    stopClient();
}

int LocationClient::rowCount(const QModelIndex& parent) const
{
    if (parent.isValid())
        return 0;
    return m_satellites.count();
}

QVariant LocationClient::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() >= m_satellites.count())
        return QVariant();

    const Satellite& satellite = m_satellites.at(index.row());
    switch (role) {
    case SatelliteIdentifierRole:
        return satellite.identifier;
    case SignalStrengthRole:
        return satellite.signalStrength;
    case InUseRole:
        return satellite.inUse;
    default:
        break;
    }
    return QVariant();
}

QHash<int, QByteArray> LocationClient::roleNames() const
{
    QHash<int, QByteArray> roles;
    roles[SatelliteIdentifierRole] = "satelliteIdentifier";
    roles[SignalStrengthRole] = "signalStrength";
    roles[InUseRole] = "isInUse";
    return roles;
}

void LocationClient::setActive(bool active)
{
    if (m_active == active)
        return;
    m_active = active;
    if (m_active)
        startClient();
    else
        stopClient();
    emit activeChanged();
}

bool LocationClient::gpsAvailable() const
{
    /* The serial GNSS receiver device used by the gps provider */
    return QFile::exists(QStringLiteral("/dev/ttyACM0"))
        || QFile::exists(QStringLiteral("/dev/gnss0"));
}

void LocationClient::setLocationEnabled(bool enabled)
{
    if (enabled == m_locationEnabled)
        return;
    QDBusInterface settings(kSettingsService, kSettingsPath, kSettingsInterface,
                            QDBusConnection::systemBus());
    settings.call(QStringLiteral("SetLocationEnabled"), enabled);
}

void LocationClient::setGpsEnabled(bool enabled)
{
    if (enabled == m_gpsEnabled)
        return;
    QDBusInterface settings(kSettingsService, kSettingsPath, kSettingsInterface,
                            QDBusConnection::systemBus());
    settings.call(QStringLiteral("SetGpsEnabled"), enabled);
}

void LocationClient::setMlsEnabled(bool enabled)
{
    if (enabled == m_mlsEnabled)
        return;
    QDBusInterface settings(kSettingsService, kSettingsPath, kSettingsInterface,
                            QDBusConnection::systemBus());
    settings.call(QStringLiteral("SetMlsEnabled"), enabled);
}

void LocationClient::querySettings()
{
    QDBusInterface settings(kSettingsService, kSettingsPath, kSettingsInterface,
                            QDBusConnection::systemBus());

    QDBusReply<bool> locationEnabled =
        settings.call(QStringLiteral("GetLocationEnabled"));
    if (locationEnabled.isValid() && locationEnabled.value() != m_locationEnabled) {
        m_locationEnabled = locationEnabled.value();
        emit locationEnabledChanged();
    }

    QDBusReply<bool> gpsEnabled =
        settings.call(QStringLiteral("GetGpsEnabled"));
    if (gpsEnabled.isValid() && gpsEnabled.value() != m_gpsEnabled) {
        m_gpsEnabled = gpsEnabled.value();
        emit gpsEnabledChanged();
    }

    QDBusReply<bool> mlsEnabled =
        settings.call(QStringLiteral("GetMlsEnabled"));
    if (mlsEnabled.isValid() && mlsEnabled.value() != m_mlsEnabled) {
        m_mlsEnabled = mlsEnabled.value();
        emit mlsEnabledChanged();
    }
}

void LocationClient::startClient()
{
    if (!m_clientPath.isEmpty() || m_clientStarting)
        return;

    QDBusInterface master(kMasterService, kMasterPath, kMasterService,
                          QDBusConnection::systemBus());
    QDBusPendingCall call = master.asyncCall(QStringLiteral("Create"));
    m_clientStarting = true;

    auto* watcher = new QDBusPendingCallWatcher(call, this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher* w) {
        w->deleteLater();
        QDBusPendingReply<QDBusObjectPath> reply = *w;
        m_clientStarting = false;
        if (reply.isError()) {
            qWarning() << "LocationClient: cannot create master client:" << reply.error().message();
            return;
        }
        m_clientPath = reply.value().path();
        onMasterClientCreated();
    });
}

void LocationClient::stopClient()
{
    if (m_clientPath.isEmpty())
        return;

    QDBusConnection bus = QDBusConnection::systemBus();
    bus.disconnect(kMasterService, m_clientPath, QStringLiteral("org.freedesktop.Geoclue.Position"),
                   QStringLiteral("PositionChanged"), this,
                   SLOT(onPositionChanged(int,int,double,double,double)));
    bus.disconnect(kMasterService, m_clientPath, QStringLiteral("org.freedesktop.Geoclue.Satellite"),
                   QStringLiteral("SatelliteChanged"), QStringList(), QString(),
                   this, SLOT(onSatelliteChanged(QDBusMessage)));
    bus.disconnect(kMasterService, m_clientPath, QStringLiteral("org.freedesktop.Geoclue.MasterClient"),
                   QStringLiteral("PositionProviderChanged"), this,
                   SLOT(onProviderChanged(QString,QString,QString,QString)));

    QDBusInterface client(kMasterService, m_clientPath,
                           QStringLiteral("org.freedesktop.Geoclue.MasterClient"),
                           QDBusConnection::systemBus());
    client.asyncCall(QStringLiteral("RemoveReference"));

    m_clientPath.clear();
}

void LocationClient::onMasterClientCreated()
{
    QDBusConnection bus = QDBusConnection::systemBus();

    bus.connect(kMasterService, m_clientPath, QStringLiteral("org.freedesktop.Geoclue.Position"),
                QStringLiteral("PositionChanged"), this,
                SLOT(onPositionChanged(int,int,double,double,double)));
    bus.connect(kMasterService, m_clientPath, QStringLiteral("org.freedesktop.Geoclue.Satellite"),
                QStringLiteral("SatelliteChanged"), QStringList(), QString(),
                this, SLOT(onSatelliteChanged(QDBusMessage)));
    bus.connect(kMasterService, m_clientPath, QStringLiteral("org.freedesktop.Geoclue.MasterClient"),
                QStringLiteral("PositionProviderChanged"), this,
                SLOT(onProviderChanged(QString,QString,QString,QString)));

    QDBusInterface client(kMasterService, m_clientPath,
                           QStringLiteral("org.freedesktop.Geoclue.MasterClient"),
                           QDBusConnection::systemBus());
    /* street level accuracy, updates wanted, all resources */
    client.asyncCall(QStringLiteral("SetRequirements"), 3, 1, true, 3);
    client.asyncCall(QStringLiteral("PositionStart"));

    /* Initial provider name */
    QDBusInterface master(kMasterService, kMasterPath, kMasterService,
                           QDBusConnection::systemBus());
    QDBusPendingCall call = master.asyncCall(QStringLiteral("GetPositionProvider"));
    auto* watcher = new QDBusPendingCallWatcher(call, this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this](QDBusPendingCallWatcher* w) {
        w->deleteLater();
        QDBusPendingReply<QString, QString, QString, QString> reply = *w;
        if (reply.isError())
            return;
        if (reply.argumentAt<0>() != m_provider) {
            m_provider = reply.argumentAt<0>();
            emit providerChanged();
        }
    });
}

void LocationClient::onPositionChanged(int fields, int timestamp, double latitude,
                                       double longitude, double altitude)
{
    Q_UNUSED(fields)
    Q_UNUSED(timestamp)
    Q_UNUSED(altitude)

    m_positionValid = true;
    m_latitude = latitude;
    m_longitude = longitude;
    emit positionChanged();
}

void LocationClient::onSatelliteChanged(const QDBusMessage& message)
{
    const QVariantList arguments = message.arguments();
    if (arguments.count() != 5)
        return;

    QVector<Satellite> satellites;
    QList<int> usedPrn;

    /* used_prn: ai */
    const QDBusArgument usedArg = arguments.at(3).value<QDBusArgument>();
    usedArg.beginArray();
    while (!usedArg.atEnd()) {
        int prn = 0;
        usedArg >> prn;
        usedPrn.append(prn);
    }
    usedArg.endArray();

    /* sat_info: a(idid) - prn, elevation(double), azimuth(double), snr(int) */
    const QDBusArgument satsArg = arguments.at(4).value<QDBusArgument>();
    satsArg.beginArray();
    while (!satsArg.atEnd()) {
        satsArg.beginStructure();
        int prn = 0;
        double elevation = 0;
        double azimuth = 0;
        int snr = 0;
        satsArg >> prn >> elevation >> azimuth >> snr;
        satsArg.endStructure();
        Q_UNUSED(elevation)
        Q_UNUSED(azimuth)

        Satellite satellite;
        satellite.identifier = prn;
        satellite.signalStrength = snr;
        satellite.inUse = usedPrn.contains(prn);
        satellites.append(satellite);
    }
    satsArg.endArray();

    beginResetModel();
    m_satellites = satellites;
    endResetModel();

    const bool valid = !m_satellites.isEmpty();
    if (m_valid != valid) {
        m_valid = valid;
        emit validChanged();
    }
}

void LocationClient::onProviderChanged(const QString& name, const QString& description,
                                       const QString& service, const QString& path)
{
    Q_UNUSED(description)
    Q_UNUSED(service)
    Q_UNUSED(path)

    if (name != m_provider) {
        m_provider = name;
        emit providerChanged();
    }
}

void LocationClient::onLocationEnabledChanged(bool enabled)
{
    if (enabled == m_locationEnabled)
        return;
    m_locationEnabled = enabled;
    emit locationEnabledChanged();
}

void LocationClient::onGpsEnabledChanged(bool enabled)
{
    if (enabled == m_gpsEnabled)
        return;
    m_gpsEnabled = enabled;
    emit gpsEnabledChanged();
}

void LocationClient::onMlsEnabledChanged(bool enabled)
{
    if (enabled == m_mlsEnabled)
        return;
    m_mlsEnabled = enabled;
    emit mlsEnabledChanged();
}
