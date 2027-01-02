// SPDX-License-Identifier: LGPL-2.0-or-later
#include "locationclient.h"

#include <QDBusConnection>
#include <QtTest>

// The settings interface of locationd
class FakeLocationSettings : public QObject {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.nemomobile.location.Settings")

public:
    bool locationEnabled = false;

public slots:
    bool GetLocationEnabled() { return locationEnabled; }
    void SetLocationEnabled(bool enabled)
    {
        // Like locationd: no signal when nothing changes
        if (enabled == locationEnabled)
            return;
        locationEnabled = enabled;
        emit LocationEnabledChanged(enabled);
    }
    bool GetGpsEnabled() { return true; }
    void SetGpsEnabled(bool) { }
    bool GetMlsEnabled() { return true; }
    void SetMlsEnabled(bool) { }

signals:
    void LocationEnabledChanged(bool enabled);
};

class ut_locationclient : public QObject {
    Q_OBJECT

private slots:
    // The settings page was opened before locationd ran: the switch shows the default "on", location is off.
    // Switching off and on again must reach the daemon.
    void test_enableAfterStartWithoutDaemon()
    {
        LocationClient client;
        QCOMPARE(client.locationEnabled(), true);

        FakeLocationSettings daemon;
        QDBusConnection bus = QDBusConnection::systemBus();
        QVERIFY(bus.registerObject(QStringLiteral("/org/nemomobile/location/settings"), &daemon,
            QDBusConnection::ExportAllSlots | QDBusConnection::ExportAllSignals));
        QVERIFY(bus.registerService(QStringLiteral("org.nemomobile.location")));

        client.setLocationEnabled(false);
        QCOMPARE(client.locationEnabled(), false);

        client.setLocationEnabled(true);
        QCOMPARE(daemon.locationEnabled, true);
        QCOMPARE(client.locationEnabled(), true);

        bus.unregisterService(QStringLiteral("org.nemomobile.location"));
        bus.unregisterObject(QStringLiteral("/org/nemomobile/location/settings"));
    }
};

int main(int argc, char* argv[])
{
    // dbus-run-session gives a private session bus; LocationClient uses the system bus
    qputenv("DBUS_SYSTEM_BUS_ADDRESS", qgetenv("DBUS_SESSION_BUS_ADDRESS"));
    QCoreApplication app(argc, argv);
    ut_locationclient test;
    return QTest::qExec(&test, argc, argv);
}

#include "ut_locationclient.moc"
