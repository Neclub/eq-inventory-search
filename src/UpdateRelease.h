#pragma once

#include <QByteArray>
#include <QString>
#include <QUrl>

#include <optional>

// Pure helpers for the startup update check: no network, no GUI, so the tests can cover them.
namespace eq {

// What the app needs to know about a GitHub release.
struct ReleaseInfo {
    QString version;      // "3.1.0" (the tag without a leading "v")
    QUrl installerUrl;    // the .msi asset on GitHub
    QString sha256;       // lower-case hex digest from GitHub, empty when GitHub did not send one
    qint64 size = 0;      // installer size in bytes (0 when unknown)
    QUrl pageUrl;         // the release page, for "What's new"
};

// True when `candidate` is a higher version than `current`. Both may start with "v".
// An unreadable version is never newer.
bool isNewerVersion(const QString &candidate, const QString &current);

// Reads the JSON GitHub returns for ".../releases/latest". Returns nothing for drafts, pre-releases,
// unreadable JSON, a release with no .msi asset, or an installer that does not live on this
// project's own GitHub releases page.
std::optional<ReleaseInfo> parseLatestRelease(const QByteArray &json);

// Only installers from this project's GitHub releases are ever downloaded and run.
bool isTrustedInstallerUrl(const QUrl &url);

} // namespace eq
