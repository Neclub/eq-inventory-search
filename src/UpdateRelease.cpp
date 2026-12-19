#include "UpdateRelease.h"

#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QVersionNumber>

namespace eq {

namespace {

// "v3.1.0" -> 3.1.0. Returns a null version when the text is not a dotted number.
QVersionNumber parseVersion(QString text)
{
    text = text.trimmed();
    if (text.startsWith(QLatin1Char('v'), Qt::CaseInsensitive))
        text.remove(0, 1);
    qsizetype used = 0;
    const QVersionNumber version = QVersionNumber::fromString(text, &used);
    // Anything left over ("3.1.0-beta") means this is not a plain release number.
    return used == text.size() ? version : QVersionNumber();
}

} // namespace

bool isNewerVersion(const QString &candidate, const QString &current)
{
    const QVersionNumber a = parseVersion(candidate);
    const QVersionNumber b = parseVersion(current);
    if (a.isNull() || b.isNull())
        return false;
    return QVersionNumber::compare(a, b) > 0;
}

bool isTrustedInstallerUrl(const QUrl &url)
{
    return url.isValid() && url.scheme() == QLatin1String("https")
        && url.host() == QLatin1String("github.com")
        && url.path().startsWith(QLatin1String("/Neclub/eq-offline-inventory-search/releases/download/"));
}

std::optional<ReleaseInfo> parseLatestRelease(const QByteArray &json)
{
    const QJsonDocument doc = QJsonDocument::fromJson(json);
    if (!doc.isObject())
        return std::nullopt;
    const QJsonObject release = doc.object();
    if (release.value(QLatin1String("draft")).toBool() || release.value(QLatin1String("prerelease")).toBool())
        return std::nullopt;

    ReleaseInfo info;
    QString tag = release.value(QLatin1String("tag_name")).toString().trimmed();
    if (tag.startsWith(QLatin1Char('v'), Qt::CaseInsensitive))
        tag.remove(0, 1);
    if (parseVersion(tag).isNull())
        return std::nullopt;
    info.version = tag;
    info.pageUrl = QUrl(release.value(QLatin1String("html_url")).toString());

    const QJsonArray assets = release.value(QLatin1String("assets")).toArray();
    for (const QJsonValue &value : assets) {
        const QJsonObject asset = value.toObject();
        if (!asset.value(QLatin1String("name")).toString().endsWith(QLatin1String(".msi"), Qt::CaseInsensitive))
            continue;
        const QUrl url(asset.value(QLatin1String("browser_download_url")).toString());
        if (!isTrustedInstallerUrl(url))
            continue;
        info.installerUrl = url;
        info.size = static_cast<qint64>(asset.value(QLatin1String("size")).toDouble());

        // GitHub publishes "sha256:<hex>" for each asset; keep only the hex.
        const QString digest = asset.value(QLatin1String("digest")).toString();
        if (digest.startsWith(QLatin1String("sha256:"), Qt::CaseInsensitive))
            info.sha256 = digest.mid(7).trimmed().toLower();
        return info;
    }
    return std::nullopt;
}

} // namespace eq
