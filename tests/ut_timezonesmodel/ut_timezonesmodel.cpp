#include "timezonesmodel.h"

#include <QSignalSpy>
#include <QTest>

class Ut_TimeZonesModel : public QObject {
    Q_OBJECT

private:
    static QStringList names(const TimeZonesModel& model)
    {
        const int nameRole = model.roleNames().key("name");
        QStringList names;
        for (int row = 0; row < model.rowCount(); ++row) {
            names.append(model.data(model.index(row), nameRole).toString());
        }
        return names;
    }

private slots:
    void sortedByName()
    {
        const TimeZonesModel model;
        const QStringList zones = names(model);
        QVERIFY(zones.count() > 100);
        QStringList sorted = zones;
        sorted.sort();
        QCOMPARE(zones, sorted);
    }

    void indexOf()
    {
        TimeZonesModel model;
        QCOMPARE(model.indexOf("Europe/Prague"), names(model).indexOf("Europe/Prague"));
        QVERIFY(model.indexOf("Europe/Prague") >= 0);
        QCOMPARE(model.indexOf("Nowhere"), -1);
        QCOMPARE(model.indexOf(QString()), -1);

        // The index is the one in the filtered list
        model.search("prag");
        QCOMPARE(model.indexOf("Europe/Prague"), 0);
        QCOMPARE(model.indexOf("Asia/Tokyo"), -1);
    }

    void search()
    {
        TimeZonesModel model;
        const int all = model.rowCount();
        QSignalSpy resetSpy(&model, &QAbstractItemModel::modelReset);
        model.search("PRAGUE");
        QCOMPARE(names(model), QStringList("Europe/Prague"));
        model.search("no such zone");
        QCOMPARE(model.rowCount(), 0);
        model.search(QString());
        QCOMPARE(model.rowCount(), all);
        QCOMPARE(resetSpy.count(), 3);
    }
};

QTEST_GUILESS_MAIN(Ut_TimeZonesModel)
#include "ut_timezonesmodel.moc"
