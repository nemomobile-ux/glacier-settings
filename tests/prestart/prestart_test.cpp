// SPDX-License-Identifier: LGPL-2.0-or-later
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QFile>
#include <QProcess>
#include <QTemporaryDir>
#include <QTest>

static const QString appService = QStringLiteral("org.glacier.glacier_settings");

// glacier-settings started from the launcher or a terminal, then glacier-settings-prestart.service
class PrestartTest : public QObject {
    Q_OBJECT
private slots:
    void initTestCase();
    void cleanupTestCase();
    void startedWithoutPrestart();
    void secondPrestartExits();
    void unitRestartsOnFailureOnly();

private:
    QTemporaryDir m_home;
    QProcess m_settings;
};

void PrestartTest::initTestCase()
{
    QVERIFY(QDBusConnection::sessionBus().isConnected());
    QProcessEnvironment environment = QProcessEnvironment::systemEnvironment();
    environment.insert("HOME", m_home.path());
    environment.insert("XDG_DATA_HOME", m_home.path() + "/.local/share");
    environment.insert("XDG_CONFIG_HOME", m_home.path() + "/.config");
    environment.insert("XDG_CACHE_HOME", m_home.path() + "/.cache");
    m_settings.setProcessEnvironment(environment);
    m_settings.setProcessChannelMode(QProcess::ForwardedChannels);
    m_settings.start(SETTINGS, QStringList());
    QVERIFY(m_settings.waitForStarted());
}

void PrestartTest::cleanupTestCase()
{
    m_settings.kill();
    m_settings.waitForFinished();
}

void PrestartTest::startedWithoutPrestart()
{
    QDBusConnectionInterface* bus = QDBusConnection::sessionBus().interface();
    QTRY_VERIFY_WITH_TIMEOUT(bus->isServiceRegistered(appService), 120000);
    QCOMPARE(bus->servicePid(appService).value(), uint(m_settings.processId()));
}

void PrestartTest::secondPrestartExits()
{
    QProcess prestart;
    prestart.setProcessChannelMode(QProcess::ForwardedChannels);
    prestart.start(SETTINGS, { "-p" });
    QVERIFY(prestart.waitForFinished(120000));
    QCOMPARE(prestart.exitStatus(), QProcess::NormalExit);
    QCOMPARE(prestart.exitCode(), 0);
    QCOMPARE(QDBusConnection::sessionBus().interface()->servicePid(appService).value(), uint(m_settings.processId()));
}

// Restart=always would start the second -p of secondPrestartExits() again until the start limit
void PrestartTest::unitRestartsOnFailureOnly()
{
    QFile unit(UNIT);
    QVERIFY(unit.open(QIODevice::ReadOnly | QIODevice::Text));
    QStringList restart;
    for (const QByteArray& line : unit.readAll().split('\n')) {
        if (line.startsWith("Restart=")) {
            restart.append(QString::fromUtf8(line));
        }
    }
    QCOMPARE(restart, QStringList({ "Restart=on-failure" }));
}

QTEST_GUILESS_MAIN(PrestartTest)
#include "prestart_test.moc"
