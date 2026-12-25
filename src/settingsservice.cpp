// SPDX-License-Identifier: LGPL-2.0-or-later
#include "settingsservice.h"

#include <QDBusConnection>
#include <QDBusError>
#include <QDebug>
#include <QQuickWindow>

SettingsService::SettingsService(QQuickWindow* window)
    : QObject(window)
    , m_window(window)
{
    QDBusConnection sessionBus = QDBusConnection::sessionBus();
    if (!sessionBus.registerObject("/", this, QDBusConnection::ExportAllSlots)
        || !sessionBus.registerService("org.nemomobile.qmlsettings")) {
        qWarning() << "Cannot register org.nemomobile.qmlsettings:" << sessionBus.lastError().message();
    }
}

// openSettingsPage() of glacier-settings.qml; DBusAdaptor of Nemo.DBus cannot call QML functions on Qt 6
void SettingsService::openSettingsPage(const QString& plugin, const QString& extended)
{
    QMetaObject::invokeMethod(m_window, "openSettingsPage", Q_ARG(QVariant, plugin), Q_ARG(QVariant, extended));
    if (!m_window->isVisible()) {
        m_window->show();
    }
    m_window->raise();
    m_window->requestActivate();
}
