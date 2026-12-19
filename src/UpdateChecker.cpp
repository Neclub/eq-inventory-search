#include "UpdateChecker.h"

#include <QCoreApplication>
#include <QDir>
#include <QFileInfo>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QProcess>
#include <QSettings>
#include <QTimer>

#include <qt_windows.h>

namespace {

const QUrl kLatestReleaseUrl(
    QStringLiteral("https://api.github.com/repos/Neclub/eq-offline-inventory-search/releases/latest"));

constexpr int kCheckTimeoutMs = 15000;
constexpr int kDownloadStallMs = 30000;

// Everything the update downloads goes in here; it is cleared on the next launch.
QString downloadFolder()
{
    return QDir(QDir::tempPath()).filePath(QStringLiteral("EQOfflineInventory-update"));
}

QByteArray userAgent(const QString &version)
{
    return "EQOfflineInventory/" + version.toUtf8();
}

} // namespace

UpdateChecker::UpdateChecker(QObject *parent)
    : QObject(parent)
{
    // EQ_UPDATE_TEST_VERSION pretends to be an older version, to try the update dialog on a release
    // that is not actually newer.
    currentVersion_ = qEnvironmentVariable("EQ_UPDATE_TEST_VERSION", QCoreApplication::applicationVersion());
    QDir(downloadFolder()).removeRecursively();
}

UpdateChecker::~UpdateChecker()
{
    if (reply_) {
        reply_->disconnect(this);
        reply_->abort();
    }
}

void UpdateChecker::setState(const QString &state, const QString &message)
{
    state_ = state;
    message_ = message;
    emit stateChanged();
}

void UpdateChecker::checkForUpdates(bool userRequested)
{
    if (state_ == QLatin1String("checking") || state_ == QLatin1String("downloading")
        || state_ == QLatin1String("installing")) {
        if (userRequested)
            emit dialogRequested();
        return;
    }

    userRequested_ = userRequested;
    release_.reset();
    setState(QStringLiteral("checking"));
    if (userRequested_)
        emit dialogRequested();

    QNetworkRequest request(kLatestReleaseUrl);
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setHeader(QNetworkRequest::UserAgentHeader, userAgent(currentVersion_));
    request.setTransferTimeout(kCheckTimeoutMs);
    reply_ = network_.get(request);
    connect(reply_, &QNetworkReply::finished, this, &UpdateChecker::handleCheckFinished);
}

void UpdateChecker::handleCheckFinished()
{
    QNetworkReply *reply = reply_.data();
    if (!reply)
        return;
    reply->deleteLater();

    // A failed quiet check stays quiet: being offline is normal for this app.
    const auto giveUp = [this](const QString &message) {
        if (userRequested_)
            setState(QStringLiteral("failed"), message);
        else
            setState(QStringLiteral("idle"));
    };

    if (reply->error() != QNetworkReply::NoError) {
        giveUp(QStringLiteral("Could not reach GitHub. Check your internet connection and try again."));
        return;
    }
    const auto info = eq::parseLatestRelease(reply->readAll());
    if (!info) {
        giveUp(QStringLiteral("Could not read the latest release information from GitHub."));
        return;
    }

    if (!eq::isNewerVersion(info->version, currentVersion_)) {
        setState(userRequested_ ? QStringLiteral("upToDate") : QStringLiteral("idle"));
        return;
    }
    release_ = info;
    setState(QStringLiteral("available"));
    emit dialogRequested();
}

void UpdateChecker::downloadAndInstall()
{
    if (state_ != QLatin1String("available") || !release_)
        return;

    const QString folder = downloadFolder();
    QDir(folder).removeRecursively();
    if (!QDir().mkpath(folder)) {
        setState(QStringLiteral("failed"), QStringLiteral("Could not create a temporary folder for the download."));
        return;
    }
    download_.setFileName(QDir(folder).filePath(
        QStringLiteral("EQOfflineInventory-Setup-%1.msi").arg(release_->version)));
    if (!download_.open(QIODevice::WriteOnly)) {
        setState(QStringLiteral("failed"), QStringLiteral("Could not save the download to your temporary folder."));
        return;
    }
    hash_ = std::make_unique<QCryptographicHash>(QCryptographicHash::Sha256);

    progress_ = 0;
    emit progressChanged();
    setState(QStringLiteral("downloading"));

    QNetworkRequest request(release_->installerUrl);
    request.setHeader(QNetworkRequest::UserAgentHeader, userAgent(currentVersion_));
    // GitHub sends release downloads on to its file servers; follow that, but only over https.
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    request.setTransferTimeout(kDownloadStallMs);
    reply_ = network_.get(request);

    QNetworkReply *reply = reply_.data();
    connect(reply, &QNetworkReply::readyRead, this, [this, reply] {
        const QByteArray chunk = reply->readAll();
        if (download_.write(chunk) != chunk.size()) {
            reply->abort();   // finished() then reports the failed write
            return;
        }
        hash_->addData(chunk);
    });
    connect(reply, &QNetworkReply::downloadProgress, this, [this](qint64 received, qint64 total) {
        const qint64 expected = total > 0 ? total : (release_ ? release_->size : 0);
        progress_ = expected > 0 ? qBound(0.0, static_cast<double>(received) / static_cast<double>(expected), 1.0) : 0.0;
        emit progressChanged();
    });
    connect(reply, &QNetworkReply::finished, this, &UpdateChecker::handleDownloadFinished);
}

void UpdateChecker::handleDownloadFinished()
{
    QNetworkReply *reply = reply_.data();
    if (!reply)
        return;
    reply->deleteLater();

    // The user pressed Cancel: the state is already "idle", just clean up.
    if (state_ != QLatin1String("downloading")) {
        removeDownload();
        return;
    }

    const bool diskProblem = download_.error() != QFileDevice::NoError;
    download_.close();

    if (diskProblem) {
        failDownload(QStringLiteral("Could not write the update to your temporary folder. Is the disk full?"));
        return;
    }
    if (reply->error() != QNetworkReply::NoError) {
        failDownload(QStringLiteral("The download did not finish. Check your internet connection and try again."));
        return;
    }
    if (release_ && release_->size > 0 && QFileInfo(download_).size() != release_->size) {
        failDownload(QStringLiteral("The downloaded file is the wrong size, so it was not installed."));
        return;
    }
    // GitHub publishes a SHA-256 for each release file; refuse anything that does not match.
    if (release_ && !release_->sha256.isEmpty()
        && QString::fromLatin1(hash_->result().toHex()).toLower() != release_->sha256) {
        failDownload(QStringLiteral("The downloaded file did not match GitHub's checksum, so it was not installed."));
        return;
    }

    progress_ = 1;
    emit progressChanged();
    launchInstaller(download_.fileName());
}

void UpdateChecker::failDownload(const QString &message)
{
    removeDownload();
    setState(QStringLiteral("failed"), message);
}

void UpdateChecker::removeDownload()
{
    if (download_.isOpen())
        download_.close();
    if (!download_.fileName().isEmpty())
        QFile::remove(download_.fileName());
}

void UpdateChecker::cancel()
{
    if (state_ == QLatin1String("installing"))
        return;
    const bool wasDownloading = state_ == QLatin1String("downloading");
    setState(QStringLiteral("idle"));
    if (wasDownloading && reply_)
        reply_->abort();   // handleDownloadFinished() deletes the partial file
}

void UpdateChecker::launchInstaller(const QString &msiPath)
{
    setState(QStringLiteral("installing"));

    const QString exe = QDir::toNativeSeparators(QCoreApplication::applicationFilePath());
    const QString msi = QDir::toNativeSeparators(msiPath);

    // The installer keeps a desktop shortcut only when told to, so pass on the user's earlier choice.
    const QSettings installerKey(QStringLiteral("HKEY_CURRENT_USER\\Software\\EQOfflineInventory\\Installer"),
                                 QSettings::NativeFormat);
    const QString desktop = installerKey.value(QStringLiteral("DesktopShortcut")).toInt() == 1
        ? QStringLiteral(" INSTALLDESKTOPSHORTCUT=1") : QString();

    // Windows batch files treat % specially; doubling it keeps odd folder names intact.
    const auto quoted = [](const QString &path) {
        return QStringLiteral("\"%1\"").arg(QString(path).replace(QLatin1Char('%'), QLatin1String("%%")));
    };

    // The script waits a moment for this window to close, upgrades in place with Windows Installer's
    // progress-only window, then reopens the app (the new version, or the old one if setup failed).
    // "start /wait" is needed because a batch file does not wait for windowed programs like msiexec.
    const QString script = QDir(downloadFolder()).filePath(QStringLiteral("install-update.cmd"));
    QFile file(script);
    if (!file.open(QIODevice::WriteOnly)) {
        failDownload(QStringLiteral("Could not prepare the installer."));
        return;
    }
    const QString lines = QStringLiteral(
        "@echo off\r\n"
        "ping -n 4 127.0.0.1 >nul\r\n"
        "start \"\" /wait msiexec /i %1 /passive /norestart%2\r\n"
        "start \"\" %3\r\n")
        .arg(quoted(msi), desktop, quoted(exe));
    file.write(lines.toLocal8Bit());
    file.close();

    QProcess process;
    process.setProgram(QStringLiteral("cmd.exe"));
    process.setArguments({QStringLiteral("/c"), QDir::toNativeSeparators(script)});
    process.setCreateProcessArgumentsModifier([](QProcess::CreateProcessArguments *args) {
        args->flags |= CREATE_NO_WINDOW;
    });
    if (!process.startDetached()) {
        failDownload(QStringLiteral("Could not start the installer."));
        return;
    }
    QTimer::singleShot(250, qApp, &QCoreApplication::quit);
}
