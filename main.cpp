#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTranslator>
#include <QLocale>
#include <QDebug>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName("MultiLanguage");
    app.setOrganizationName("Demo");

    // --- Translator setup ---
    QTranslator translator;

    // Expose a helper object so QML can request language switches
    QQmlApplicationEngine engine;

    // Load initial language from system locale (fallback to English)
    auto loadLanguage = [&](const QString &lang) -> bool {
        translator.load(QString(":/i18n/app_%1").arg(lang));
        return app.installTranslator(&translator);
    };

    const QString defaultLang =
        QLocale::system().name().startsWith("tr") ? "tr" : "en";
    loadLanguage(defaultLang);

    // Expose the load function and current language to QML via a context property
    engine.rootContext()->setContextProperty("currentLang", defaultLang);

    // Re-expose whenever QML requests a change via a signal
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &engine, [](QObject *obj, const QUrl &) {
                         if (!obj) {
                             qWarning() << "Failed to create root QML object";
                         }
                     });

    // QML callable slot: LanguageSwitcher lives in C++
    // We use a simple QObject subclass exposed as a context property
    struct LanguageSwitcher : public QObject {
        Q_OBJECT
    public:
        LanguageSwitcher(QQmlApplicationEngine &eng, QTranslator &tr, QObject *parent = nullptr)
            : QObject(parent), m_engine(eng), m_translator(tr) {}

        Q_INVOKABLE void setLanguage(const QString &lang) {
            m_translator.load(QString(":/i18n/app_%1").arg(lang));
            QCoreApplication::installTranslator(&m_translator);
            m_engine.rootContext()->setContextProperty("currentLang", lang);
            // Reload QML to apply retranslation
            m_engine.retranslate();
        }

    private:
        QQmlApplicationEngine &m_engine;
        QTranslator &m_translator;
    };

    LanguageSwitcher switcher(engine, translator);
    engine.rootContext()->setContextProperty("languageSwitcher", &switcher);

    const QUrl url(u"qrc:/MultiLanguage/main.qml"_qs);
    engine.load(url);

    return app.exec();
}

#include "main.moc"
