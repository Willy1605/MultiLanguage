#include "ToolLauncher.h"

#include <QCoreApplication>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>

ToolLauncher::ToolLauncher(QObject *parent) : QObject(parent)
{
    loadTools();
}

ToolLauncher::~ToolLauncher()
{
    // Disconnect before killing so lambdas don't fire on a partially-destroyed object
    for (QProcess *proc : std::as_const(m_processes)) {
        proc->disconnect();
        proc->kill();
    }
}

void ToolLauncher::loadTools()
{
    // Prefer an editable copy next to the executable; fall back to the embedded resource
    QString path = QCoreApplication::applicationDirPath() + "/tools.json";
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        file.setFileName(":/tools.json");
        if (!file.open(QIODevice::ReadOnly))
            return;
    }

    const QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    if (!doc.isObject())
        return;

    m_tools.clear();
    for (const QJsonValue &v : doc.object().value("tools").toArray()) {
        const QJsonObject obj = v.toObject();
        QVariantMap map;
        map["id"]    = obj["id"].toString();
        map["name"]  = obj["name"].toString();
        map["path"]  = obj["path"].toString();
        map["icon"]  = obj["icon"].toString();
        map["color"] = obj["color"].toString("#3498db");
        m_tools.append(map);
    }
    emit toolsChanged();
}

void ToolLauncher::launchTool(const QString &id)
{
    // Locate the tool definition
    QVariantMap toolMap;
    for (const QVariant &v : std::as_const(m_tools)) {
        const QVariantMap m = v.toMap();
        if (m["id"].toString() == id) { toolMap = m; break; }
    }
    if (toolMap.isEmpty())
        return;

    // If already running, just switch focus to its tab
    if (m_processes.contains(id)) {
        emit toolOpened(id);
        return;
    }

    auto *proc = new QProcess(this);
    proc->setProgram(toolMap["path"].toString());
    m_processes.insert(id, proc);

    // Add tab immediately so the UI responds before the process even starts
    m_openedTools.append(toolMap);
    emit openedToolsChanged();
    emit toolOpened(id);

    // Remove tab when process finishes (natural exit or terminated)
    connect(proc, &QProcess::finished, this,
            [this, id](int, QProcess::ExitStatus) {
                m_processes.remove(id);
                for (int i = 0; i < m_openedTools.size(); ++i) {
                    if (m_openedTools.at(i).toMap()["id"].toString() == id) {
                        m_openedTools.removeAt(i);
                        emit openedToolsChanged();
                        break;
                    }
                }
            });

    // Also remove tab if the binary couldn't be found / failed to start
    connect(proc, &QProcess::errorOccurred, this,
            [this, id](QProcess::ProcessError error) {
                if (error != QProcess::FailedToStart)
                    return;
                m_processes.remove(id);
                for (int i = 0; i < m_openedTools.size(); ++i) {
                    if (m_openedTools.at(i).toMap()["id"].toString() == id) {
                        m_openedTools.removeAt(i);
                        emit openedToolsChanged();
                        break;
                    }
                }
            });

    proc->start();
}

void ToolLauncher::closeTool(const QString &id)
{
    if (QProcess *proc = m_processes.value(id))
        proc->terminate();
}
