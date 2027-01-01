#include "locationclient.h"
#include "satellitemodel.h"

#include <QCoreApplication>
#include <QFileInfo>
#include <QQmlEngine>
#include <QtQuickTest>

static const QString LocationConf = QStringLiteral("/var/lib/location/location.conf");

class Setup : public QObject {
    Q_OBJECT

public slots:
    void applicationAvailable()
    {
        // The platform plugin is loaded; now hide the Qt position plugins, so there is no satellite source
        QCoreApplication::setLibraryPaths(QStringList());
        qmlRegisterType<SatelliteModel>("org.nemomobile.glacier.settings", 1, 0, "SatelliteModel");
        // The settings plugin registers it in the app; without locationd on the system bus it stays invalid
        qmlRegisterType<LocationClient>("org.nemomobile.glacier.settings.location", 1, 0, "LocationClient");
        m_confModified = QFileInfo(LocationConf).lastModified();
    }

    // Opening the page must not write the settings; as root it would rewrite the system file
    void cleanupTestCase()
    {
        QCOMPARE(QFileInfo(LocationConf).lastModified(), m_confModified);
    }

private:
    QDateTime m_confModified;
};

QUICK_TEST_MAIN_WITH_SETUP(ut_locationpage, Setup)
#include "ut_locationpage.moc"
