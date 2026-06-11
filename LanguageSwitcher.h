#pragma once
#include <QObject>
#include <QQmlApplicationEngine>
#include <QTranslator>
#include <QCoreApplication>

class LanguageSwitcher : public QObject
{
    Q_OBJECT
public:
    explicit LanguageSwitcher(QQmlApplicationEngine &engine,
                               QTranslator &translator,
                               QObject *parent = nullptr)
        : QObject(parent), m_engine(engine), m_translator(translator) {}

    Q_INVOKABLE void setLanguage(const QString &lang)
    {
        m_translator.load(QString(":/translations/app_%1").arg(lang));
        QCoreApplication::installTranslator(&m_translator);
        m_engine.rootContext()->setContextProperty("currentLang", lang);
        m_engine.retranslate();
    }

private:
    QQmlApplicationEngine &m_engine;
    QTranslator            &m_translator;
};
