#include "InventoryStore.h"
#include "UpdateChecker.h"

#include <QFont>
#include <QFontDatabase>
#include <QGuiApplication>
#include <QIcon>
#include <QImage>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QTimer>

namespace {

// Developer capture mode, driven by environment variables:
//   EQ_CAPTURE=out.png        save the window to this file, then exit
//   EQ_CAPTURE_FOLDER=dir     load this folder first
//   EQ_CAPTURE_THEME=name     theme to show
//   EQ_CAPTURE_FILTER=text    item name filter
//   EQ_CAPTURE_ID=number      item ID filter
//   EQ_CAPTURE_ONLY=row       show only this roster row
//   EQ_CAPTURE_COLLAPSED=1    collapse Loaded Characters
//   EQ_CAPTURE_HELP=1         open the How to use dialog
//   EQ_CAPTURE_MENU=1         open Help > Themes
//   EQ_CAPTURE_PICKER=1       open the header theme dropdown
//   EQ_CAPTURE_COPY=text      copy text as if an item name was clicked
//   EQ_CAPTURE_UPDATE=1       open the update dialog (it checks GitHub; combine with EQ_UPDATE_TEST_VERSION)
// Uses its own settings file so the real session and theme are never touched.
// EQ_UPDATE_TEST_VERSION=1.0.0 makes the update check believe this is an older version.
// Capture mode never checks for updates on its own.
bool captureRequested() { return qEnvironmentVariableIsSet("EQ_CAPTURE"); }

void runCapture(InventoryStore &store, UpdateChecker &updater, QQmlApplicationEngine &engine)
{
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    const QString out = qEnvironmentVariable("EQ_CAPTURE");

    store.clearAll();
    store.setTheme(qEnvironmentVariable("EQ_CAPTURE_THEME", QStringLiteral("Night Ledger")));
    store.setRosterCollapsed(qEnvironmentVariableIsSet("EQ_CAPTURE_COLLAPSED"));

    const auto shoot = [window, out] {
        QTimer::singleShot(900, window, [window, out] {
            window->grabWindow().save(out);
            QCoreApplication::quit();
        });
    };
    const auto arrange = [&store, &updater, window, shoot] {
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_FILTER"))
            store.setNameFilter(qEnvironmentVariable("EQ_CAPTURE_FILTER"));
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_ONLY"))
            store.showOnlyCharacter(qEnvironmentVariableIntValue("EQ_CAPTURE_ONLY"));
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_ID"))
            store.setIdFilter(qEnvironmentVariable("EQ_CAPTURE_ID"));
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_HELP"))
            QMetaObject::invokeMethod(window, "showHelp");
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_MENU"))
            QMetaObject::invokeMethod(window, "showThemeMenu");
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_PICKER"))
            QMetaObject::invokeMethod(window, "showThemePicker");
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_COPY"))
            store.copyText(qEnvironmentVariable("EQ_CAPTURE_COPY"));
        if (qEnvironmentVariableIsSet("EQ_CAPTURE_UPDATE")) {
            // Give the GitHub answer time to arrive before the picture is taken.
            updater.checkForUpdates(true);
            QTimer::singleShot(2500, window, shoot);
            return;
        }
        shoot();
    };

    const QString folder = qEnvironmentVariable("EQ_CAPTURE_FOLDER");
    if (folder.isEmpty()) {
        arrange();
        return;
    }
    auto connection = std::make_shared<QMetaObject::Connection>();
    *connection = QObject::connect(&store, &InventoryStore::busyChanged, &store, [&store, arrange, connection] {
        if (store.busy())
            return;
        QObject::disconnect(*connection);
        arrange();
    });
    store.addFolder(QUrl::fromLocalFile(folder));
}

} // namespace

int main(int argc, char *argv[])
{
    QGuiApplication::setHighDpiScaleFactorRoundingPolicy(Qt::HighDpiScaleFactorRoundingPolicy::PassThrough);
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("EQ Offline Inventory Search"));
    QGuiApplication::setOrganizationName(captureRequested() ? QStringLiteral("EQOfflineInventory-Capture")
                                                            : QStringLiteral("EQOfflineInventory"));
    QGuiApplication::setApplicationVersion(QStringLiteral(PROJECT_VERSION));
    QGuiApplication::setWindowIcon(QIcon(QStringLiteral(":/qt/qml/EQInventory/assets/icon-256.png")));

    const QStringList families = QFontDatabase::families();
    QFont font(families.contains(QStringLiteral("Segoe UI Variable Text"))
                   ? QStringLiteral("Segoe UI Variable Text")
                   : QStringLiteral("Segoe UI"));
    font.setPixelSize(15);
    font.setHintingPreference(QFont::PreferNoHinting);
    QGuiApplication::setFont(font);

    // Basic is the only stock style that allows every control to be fully restyled.
    QQuickStyle::setStyle(QStringLiteral("Basic"));

    InventoryStore store;
    qmlRegisterSingletonInstance("EQInventory.Backend", 1, 0, "Store", &store);
    UpdateChecker updater;
    qmlRegisterSingletonInstance("EQInventory.Backend", 1, 0, "Updater", &updater);

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("EQInventory", "Main");
    if (engine.rootObjects().isEmpty())
        return 1;

    if (captureRequested()) {
        runCapture(store, updater, engine);
    } else {
        store.restoreSession();
        // Quiet check shortly after the window appears: it only speaks up when a newer version exists.
        QTimer::singleShot(1500, &updater, [&updater] { updater.checkForUpdates(false); });
    }
    return QGuiApplication::exec();
}
