#pragma once
#include <QObject>
#include <QVariantList>
#include <QMap>

class QProcess;

class ToolLauncher : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList tools      READ tools      NOTIFY toolsChanged)
    Q_PROPERTY(QVariantList openedTools READ openedTools NOTIFY openedToolsChanged)

public:
    explicit ToolLauncher(QObject *parent = nullptr);
    ~ToolLauncher() override;

    QVariantList tools()       const { return m_tools; }
    QVariantList openedTools() const { return m_openedTools; }

    Q_INVOKABLE void launchTool(const QString &id);
    Q_INVOKABLE void closeTool(const QString &id);

signals:
    void toolsChanged();
    void openedToolsChanged();
    // Emitted after a tool is added to openedTools so QML can switch to its tab
    void toolOpened(const QString &id);

private:
    void loadTools();

    QVariantList              m_tools;
    QVariantList              m_openedTools;
    QMap<QString, QProcess *> m_processes;
};
