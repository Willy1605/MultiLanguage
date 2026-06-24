#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTranslator>
#include <QLocale>
#include <QDir>
#include "LanguageSwitcher.h"
#include "AppLauncher.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName("MultiLanguage");
    app.setOrganizationName("Demo");

    QTranslator translator;
    QQmlApplicationEngine engine;

    const QString defaultLang =
        QLocale::system().name().startsWith("tr") ? "tr" : "en";
    translator.load(QString(":/translations/app_%1").arg(defaultLang));
    app.installTranslator(&translator);

    LanguageSwitcher switcher(engine, translator);
    engine.rootContext()->setContextProperty("currentLang", defaultLang);
    engine.rootContext()->setContextProperty("languageSwitcher", &switcher);

    AppLauncher launcher;
    // Look for apps.json next to the executable
    const QString jsonPath = QDir(app.applicationDirPath()).filePath("apps.json");
    launcher.loadFromFile(jsonPath);
    engine.rootContext()->setContextProperty("appLauncher", &launcher);

    engine.load(QUrl(QStringLiteral("qrc:/qml/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
