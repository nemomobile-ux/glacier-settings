// SPDX-License-Identifier: LGPL-2.0-or-later
#ifndef SETTINGSSERVICE_H
#define SETTINGSSERVICE_H

#include <QObject>

class QQuickWindow;

// org.nemomobile.qmlsettings, which the control center of glacier-home calls
class SettingsService : public QObject {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.nemomobile.qmlsettings")
public:
    explicit SettingsService(QQuickWindow* window);

public slots:
    void openSettingsPage(const QString& plugin, const QString& extended);

private:
    QQuickWindow* m_window;
};

#endif // SETTINGSSERVICE_H
