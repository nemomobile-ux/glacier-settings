#include "locationsettingsplugin.h"

#include <QCoreApplication>
#include <QFile>
#include <QGeoSatelliteInfoSource>
#include <QTest>

class Ut_LocationSettingsPlugin : public QObject {
    Q_OBJECT

private slots:
    void initTestCase()
    {
        // No Qt position plugins: no satellite source, as on a device with locationd or GeoClue 2 only
        QCoreApplication::setLibraryPaths(QStringList());
        QVERIFY(QGeoSatelliteInfoSource::availableSources().isEmpty());
        QVERIFY2(QFile::exists("/var/lib/location/location.conf"),
            "the test needs the location settings file of nemo-qml-plugin-systemsettings");
    }

    void enabledWithoutSatelliteSource()
    {
        LocationSettingsPlugin plugin;
        QVERIFY(plugin.enabled());
    }
};

QTEST_GUILESS_MAIN(Ut_LocationSettingsPlugin)
#include "ut_locationsettingsplugin.moc"
