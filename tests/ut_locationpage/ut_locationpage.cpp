#include "satellitemodel.h"

#include <QCoreApplication>
#include <QQmlEngine>
#include <QtQuickTest>

class Setup : public QObject {
    Q_OBJECT

public slots:
    void applicationAvailable()
    {
        // The platform plugin is loaded; now hide the Qt position plugins, so there is no satellite source
        QCoreApplication::setLibraryPaths(QStringList());
        qmlRegisterType<SatelliteModel>("org.nemomobile.glacier.settings", 1, 0, "SatelliteModel");
    }
};

QUICK_TEST_MAIN_WITH_SETUP(ut_locationpage, Setup)
#include "ut_locationpage.moc"
