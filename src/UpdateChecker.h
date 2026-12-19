#pragma once

#include "UpdateRelease.h"

#include <QCryptographicHash>
#include <QFile>
#include <QNetworkAccessManager>
#include <QObject>
#include <QPointer>
#include <QString>
#include <QUrl>

#include <memory>
#include <optional>

class QNetworkReply;

// Asks GitHub whether a newer release exists, and (only when the user agrees) downloads the
// installer, checks it, and runs it. This is the app's only network use besides item links.
//
// `state` is one of: "idle", "checking", "upToDate", "available", "downloading", "installing", "failed".
class UpdateChecker : public QObject {
    Q_OBJECT

    Q_PROPERTY(QString state READ state NOTIFY stateChanged)
    Q_PROPERTY(QString currentVersion READ currentVersion CONSTANT)
    Q_PROPERTY(QString availableVersion READ availableVersion NOTIFY stateChanged)
    Q_PROPERTY(QUrl releaseUrl READ releaseUrl NOTIFY stateChanged)
    Q_PROPERTY(double progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(QString message READ message NOTIFY stateChanged)

public:
    explicit UpdateChecker(QObject *parent = nullptr);
    ~UpdateChecker() override;

    QString state() const { return state_; }
    QString currentVersion() const { return currentVersion_; }
    QString availableVersion() const { return release_ ? release_->version : QString(); }
    QUrl releaseUrl() const { return release_ ? release_->pageUrl : QUrl(); }
    double progress() const { return progress_; }
    QString message() const { return message_; }

    // userRequested = false is the quiet startup check: it only speaks up when an update exists.
    // userRequested = true (Help > Check for updates) also reports "up to date" and any failure.
    Q_INVOKABLE void checkForUpdates(bool userRequested);
    Q_INVOKABLE void downloadAndInstall();
    // Stops a running download, or just dismisses the current answer.
    Q_INVOKABLE void cancel();

signals:
    void stateChanged();
    void progressChanged();
    // QML should show the update dialog.
    void dialogRequested();

private:
    void setState(const QString &state, const QString &message = QString());
    void handleCheckFinished();
    void handleDownloadFinished();
    void failDownload(const QString &message);
    void removeDownload();
    void launchInstaller(const QString &msiPath);

    QNetworkAccessManager network_;
    QPointer<QNetworkReply> reply_;
    std::optional<eq::ReleaseInfo> release_;

    QString currentVersion_;
    QString state_ = QStringLiteral("idle");
    QString message_;
    double progress_ = 0;
    bool userRequested_ = false;

    QFile download_;
    std::unique_ptr<QCryptographicHash> hash_;
};
