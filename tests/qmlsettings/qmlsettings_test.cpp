// SPDX-License-Identifier: LGPL-2.0-or-later
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QProcess>
#include <QTemporaryDir>
#include <QTest>

static const QString qmlSettings = QStringLiteral("org.nemomobile.qmlsettings");

// The control center buttons of glacier-home call openSettingsPage
class QmlSettingsTest : public QObject {
    Q_OBJECT
private slots:
    void initTestCase();
    void cleanupTestCase();
    void registersName();
    void openSettingsPage();
    void showsPage();

private:
    QTemporaryDir m_home;
    QProcess m_settings;
};

void QmlSettingsTest::initTestCase()
{
    QVERIFY(QDBusConnection::sessionBus().isConnected());
    QProcessEnvironment environment = QProcessEnvironment::systemEnvironment();
    environment.insert("HOME", m_home.path());
    environment.insert("XDG_DATA_HOME", m_home.path() + "/.local/share");
    environment.insert("XDG_CONFIG_HOME", m_home.path() + "/.config");
    environment.insert("XDG_CACHE_HOME", m_home.path() + "/.cache");
    environment.insert("GLACIER_TEST_STEPS", STEPS);
    m_settings.setProcessEnvironment(environment);
    m_settings.setProcessChannelMode(QProcess::ForwardedChannels);
    // As org.nemomobile.qmlsettings.service starts it
    m_settings.start(SETTINGS, { "-p" });
    QVERIFY(m_settings.waitForStarted());
}

void QmlSettingsTest::cleanupTestCase()
{
    m_settings.kill();
    m_settings.waitForFinished();
}

void QmlSettingsTest::registersName()
{
    QDBusConnectionInterface* bus = QDBusConnection::sessionBus().interface();
    QTRY_VERIFY_WITH_TIMEOUT(bus->isServiceRegistered(qmlSettings), 120000);
    QCOMPARE(bus->servicePid(qmlSettings).value(), uint(m_settings.processId()));
}

// The call of ControlCenter.qml in glacier-home
void QmlSettingsTest::openSettingsPage()
{
    QDBusMessage message = QDBusMessage::createMethodCall(qmlSettings, "/", qmlSettings, "openSettingsPage");
    message << QStringLiteral("display") << QString();
    QDBusMessage reply = QDBusConnection::sessionBus().call(message, QDBus::Block, 120000);
    QCOMPARE(reply.type(), QDBusMessage::ReplyMessage);
}

// open-page.steps quits with 0 when the window shows the page
void QmlSettingsTest::showsPage()
{
    QVERIFY(m_settings.waitForFinished(180000));
    QCOMPARE(m_settings.exitStatus(), QProcess::NormalExit);
    QCOMPARE(m_settings.exitCode(), 0);
}

QTEST_GUILESS_MAIN(QmlSettingsTest)
#include "qmlsettings_test.moc"
