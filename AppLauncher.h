#pragma once
#include <QObject>
#include <QVariantList>
#include <QProcess>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>

class AppLauncher : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList apps READ apps NOTIFY appsChanged)

public:
    explicit AppLauncher(QObject *parent = nullptr) : QObject(parent) {}

    QVariantList apps() const { return m_apps; }

    Q_INVOKABLE bool loadFromFile(const QString &filePath)
    {
        QFile file(filePath);
        if (!file.open(QIODevice::ReadOnly))
            return false;

        QJsonParseError err;
        QJsonDocument doc = QJsonDocument::fromJson(file.readAll(), &err);
        if (err.error != QJsonParseError::NoError || !doc.isObject())
            return false;

        m_apps.clear();
        for (const QJsonValue &val : doc.object().value("apps").toArray()) {
            QJsonObject obj = val.toObject();
            QVariantMap entry;
            entry["name"] = obj.value("name").toString();
            entry["path"] = obj.value("path").toString();
            m_apps.append(entry);
        }

        emit appsChanged();
        return true;
    }

    Q_INVOKABLE void launch(const QString &path)
    {
        QProcess::startDetached(path, {});
    }

signals:
    void appsChanged();

private:
    QVariantList m_apps;
};
