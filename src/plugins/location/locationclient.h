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

#ifndef LOCATIONCLIENT_H
#define LOCATIONCLIENT_H

#include <QAbstractListModel>
#include <QDBusArgument>

/*
 * Direct D-Bus client for the locationd system service.
 *
 * - location settings are read and changed through the
 *   org.nemomobile.location.Settings interface
 * - position updates and satellite data come from the
 *   org.freedesktop.Geoclue.Master client created on demand
 */
class LocationClient : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(bool active READ active WRITE setActive NOTIFY activeChanged)
    Q_PROPERTY(bool valid READ valid NOTIFY validChanged)
    Q_PROPERTY(bool positionValid READ positionValid NOTIFY positionChanged)
    Q_PROPERTY(bool locationEnabled READ locationEnabled WRITE setLocationEnabled NOTIFY locationEnabledChanged)
    Q_PROPERTY(bool gpsEnabled READ gpsEnabled WRITE setGpsEnabled NOTIFY gpsEnabledChanged)
    Q_PROPERTY(bool gpsAvailable READ gpsAvailable CONSTANT)
    Q_PROPERTY(bool mlsEnabled READ mlsEnabled WRITE setMlsEnabled NOTIFY mlsEnabledChanged)
    Q_PROPERTY(double latitude READ latitude NOTIFY positionChanged)
    Q_PROPERTY(double longitude READ longitude NOTIFY positionChanged)
    Q_PROPERTY(QString provider READ provider NOTIFY providerChanged)

public:
    enum Roles {
        SatelliteIdentifierRole = Qt::UserRole + 1,
        SignalStrengthRole,
        InUseRole
    };

    explicit LocationClient(QObject* parent = nullptr);
    ~LocationClient() override;

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    bool active() const { return m_active; }
    void setActive(bool active);
    bool valid() const { return m_valid; }
    bool positionValid() const { return m_positionValid; }

    bool locationEnabled() const { return m_locationEnabled; }
    void setLocationEnabled(bool enabled);
    bool gpsEnabled() const { return m_gpsEnabled; }
    void setGpsEnabled(bool enabled);
    bool mlsEnabled() const { return m_mlsEnabled; }
    void setMlsEnabled(bool enabled);
    bool gpsAvailable() const;

    double latitude() const { return m_latitude; }
    double longitude() const { return m_longitude; }
    QString provider() const { return m_provider; }

signals:
    void activeChanged();
    void validChanged();
    void positionChanged();
    void providerChanged();
    void locationEnabledChanged();
    void gpsEnabledChanged();
    void mlsEnabledChanged();

private slots:
    void onMasterClientCreated();
    void onPositionChanged(int fields, int timestamp, double latitude, double longitude, double altitude);
    void onSatelliteChanged(int timestamp, int used, int visible,
                            const QDBusArgument& usedPrn, const QDBusArgument& satInfo);
    void onProviderChanged(const QString& name, const QString& description,
                            const QString& service, const QString& path);
    void onLocationEnabledChanged(bool enabled);
    void onGpsEnabledChanged(bool enabled);
    void onMlsEnabledChanged(bool enabled);

private:
    struct Satellite
    {
        int identifier = 0;
        int signalStrength = 0;
        bool inUse = false;
    };

    void startClient();
    void stopClient();
    void querySettings();

    bool m_active = false;
    bool m_valid = false;
    bool m_positionValid = false;

    bool m_locationEnabled = true;
    bool m_gpsEnabled = true;
    bool m_mlsEnabled = true;

    double m_latitude = 0.0;
    double m_longitude = 0.0;
    QString m_provider;

    QString m_clientPath;
    bool m_clientStarting = false;

    QVector<Satellite> m_satellites;
};

#endif // LOCATIONCLIENT_H
