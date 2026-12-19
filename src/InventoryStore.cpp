#include "InventoryStore.h"

#include "InventoryParser.h"

#include <QCoreApplication>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QClipboard>
#include <QGuiApplication>
#include <QLocale>
#include <QSettings>
#include <QtConcurrent/QtConcurrentRun>

#include <algorithm>
#include <map>
#include <set>
#ifdef Q_OS_WIN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

namespace {

const QString kItemUrl = QStringLiteral("https://items.eqresource.com/items.php?id=");
const QString kDefaultTheme = QStringLiteral("Night Ledger");

const QStringList &wornSlotOrder()
{
    static const QStringList order = {
        QStringLiteral("Charm"), QStringLiteral("Ear"), QStringLiteral("Head"),
        QStringLiteral("Face"), QStringLiteral("Neck"), QStringLiteral("Shoulders"),
        QStringLiteral("Arms"), QStringLiteral("Back"), QStringLiteral("Wrist"),
        QStringLiteral("Range"), QStringLiteral("Hands"), QStringLiteral("Primary"),
        QStringLiteral("Secondary"), QStringLiteral("Fingers"), QStringLiteral("Chest"),
        QStringLiteral("Legs"), QStringLiteral("Feet"), QStringLiteral("Waist"),
        QStringLiteral("Power Source"), QStringLiteral("Ammo"), QStringLiteral("Held"),
    };
    return order;
}

// Orders the Slot dropdown the way the game lays things out: worn slots,
// bags, bank, shared bank, key ring, gear list, then houses.
std::pair<int, int> slotRank(const QString &slot, eq::Group group)
{
    const auto trailingNumber = [&slot](qsizetype prefix) {
        bool ok = false;
        const int n = slot.mid(prefix).trimmed().toInt(&ok);
        return ok ? n : 0;
    };
    switch (group) {
    case eq::Group::Equipped: {
        const qsizetype i = wornSlotOrder().indexOf(slot);
        return {0, i < 0 ? 999 : static_cast<int>(i)};
    }
    case eq::Group::Bags: return {1, trailingNumber(7)};
    case eq::Group::Bank: return {2, trailingNumber(4)};
    case eq::Group::SharedBank: return {3, trailingNumber(10)};
    case eq::Group::KeyRing: return {4, 0};
    case eq::Group::GearList: return {5, 0};
    case eq::Group::RealEstate: return {6, 0};
    }
    return {7, 0};
}

bool readSystemReduceMotion()
{
#ifdef Q_OS_WIN
    BOOL animate = TRUE;
    if (SystemParametersInfoW(SPI_GETCLIENTAREAANIMATION, 0, &animate, 0))
        return animate == FALSE;
#endif
    return false;
}

std::unique_ptr<Character> buildCharacter(const eq::CharacterFiles &files, int &skipped, int &ignored)
{
    auto character = std::make_unique<Character>();
    character->name = files.name;

    if (files.inventory) {
        eq::ParseResult r = eq::parseInventoryFile(files.inventory->path);
        if (r.readFailed) {
            ++skipped;
        } else {
            character->inventoryPath = files.inventory->path;
            character->inventoryWrite = files.inventory->lastWrite;
            character->inventoryItems = std::move(r.items);
            character->inventoryItems.shrink_to_fit();
            ignored += r.skippedLines;
        }
    }
    if (files.realEstate) {
        eq::ParseResult r = eq::parseRealEstateFile(files.realEstate->path, files.name.character);
        if (r.readFailed) {
            ++skipped;
        } else {
            character->realEstatePath = files.realEstate->path;
            character->realEstateWrite = files.realEstate->lastWrite;
            character->realEstateItems = std::move(r.items);
            character->realEstateItems.shrink_to_fit();
            ignored += r.skippedLines;
        }
    }
    if (character->inventoryPath.isEmpty() && character->realEstatePath.isEmpty())
        return nullptr;
    return character;
}

InventoryStore::LoadBatch loadPicked(const std::map<QString, eq::CharacterFiles> &picked,
                                     int skipped, bool replaceExisting)
{
    InventoryStore::LoadBatch batch;
    batch.skippedFiles = skipped;
    batch.replaceExisting = replaceExisting;
    for (const auto &[key, files] : picked) {
        if (auto character = buildCharacter(files, batch.skippedFiles, batch.ignoredLines))
            batch.characters.push_back(std::move(character));
    }
    return batch;
}

InventoryStore::LoadBatch loadPaths(const QStringList &paths)
{
    std::vector<eq::DumpFile> files;
    int skipped = 0;
    for (const QString &path : paths) {
        if (std::optional<eq::DumpFile> file = eq::describeFile(path))
            files.push_back(std::move(*file));
        else
            ++skipped;
    }
    return loadPicked(eq::pickNewestFiles(files), skipped, true);
}

QSettings appSettings()
{
    return QSettings(QSettings::IniFormat, QSettings::UserScope,
                     QCoreApplication::organizationName(), QStringLiteral("EQInventory"));
}

// Up to 3.1.1 the app was "EQ Offline Inventory Search" and saved its settings under that name.
// Copy them across once so an upgrade keeps the loaded files, hidden characters, and theme.
void migrateOldSettings()
{
    const QString newFile = appSettings().fileName();
    const QString oldOrganization =
        QCoreApplication::organizationName().replace(QLatin1String("EQInventory"), QLatin1String("EQOfflineInventory"));
    const QString oldFile = QSettings(QSettings::IniFormat, QSettings::UserScope, oldOrganization,
                                      QStringLiteral("EQOfflineInventory")).fileName();
    if (QFileInfo::exists(newFile) || !QFileInfo::exists(oldFile))
        return;
    QDir().mkpath(QFileInfo(newFile).absolutePath());
    QFile::copy(oldFile, newFile);
}

} // namespace

InventoryStore::InventoryStore(QObject *parent)
    : QObject(parent)
    , groupMask_(static_cast<int>(eq::kAllGroupsExceptGearList))
    , reduceMotion_(readSystemReduceMotion())
{
    roster_.setParent(this);
    results_.setParent(this);

    nameDebounce_.setSingleShot(true);
    nameDebounce_.setInterval(120);
    connect(&nameDebounce_, &QTimer::timeout, this, &InventoryStore::refresh);

    migrateOldSettings();
    QSettings settings = appSettings();
    theme_ = settings.value(QStringLiteral("ui/theme"), kDefaultTheme).toString();
    rosterCollapsed_ = settings.value(QStringLiteral("ui/rosterCollapsed"), false).toBool();
    lastFolder_ = settings.value(QStringLiteral("session/lastFolder")).toString();
}

InventoryStore::~InventoryStore()
{
    for (auto &watcher : watchers_)
        watcher->waitForFinished();
    results_.clear();
}

// ---- filters ---------------------------------------------------------------

void InventoryStore::setNameFilter(const QString &value)
{
    if (value == nameFilter_)
        return;
    nameFilter_ = value;
    emit filtersChanged();
    nameDebounce_.start();
}

void InventoryStore::setIdFilter(const QString &value)
{
    if (value == idFilter_)
        return;
    idFilter_ = value;
    emit filtersChanged();
    nameDebounce_.start();
}

void InventoryStore::setServerFilter(const QString &value)
{
    if (value == serverFilter_)
        return;
    serverFilter_ = value;
    emit filtersChanged();
    refresh();
}

void InventoryStore::setSlotFilter(const QString &value)
{
    if (value == slotFilter_)
        return;
    slotFilter_ = value;
    emit filtersChanged();
    refresh();
}

void InventoryStore::setGroupMask(int value)
{
    if (value == groupMask_)
        return;
    groupMask_ = value;
    emit filtersChanged();
    refresh();
}

void InventoryStore::toggleGroup(int flag)
{
    setGroupMask(groupMask_ ^ flag);
}

void InventoryStore::resetFilters()
{
    nameDebounce_.stop();
    nameFilter_.clear();
    idFilter_.clear();
    serverFilter_.clear();
    slotFilter_.clear();
    groupMask_ = static_cast<int>(eq::kAllGroupsExceptGearList);
    roster_.setAllEnabled();
    emit filtersChanged();
    refresh();
    saveSession();
}

void InventoryStore::findItems()
{
    nameDebounce_.stop();
    refresh();
}

// ---- sort ------------------------------------------------------------------

void InventoryStore::sortBy(int column)
{
    if (column < 0 || column >= ResultsModel::ColumnCount)
        return;
    if (column == sortColumn_) {
        sortAscending_ = !sortAscending_;
    } else {
        sortColumn_ = column;
        sortAscending_ = true;
    }
    emit sortChanged();
    refresh();
}

// ---- status ----------------------------------------------------------------

int InventoryStore::fileCount() const
{
    int n = 0;
    for (const auto &c : roster_.characters())
        n += (c->inventoryPath.isEmpty() ? 0 : 1) + (c->realEstatePath.isEmpty() ? 0 : 1);
    return n;
}

QString InventoryStore::statusText() const
{
    const QLocale locale;
    if (busy())
        return QStringLiteral("Loading inventory files…");
    if (roster_.count() == 0 && skippedFiles_ == 0)
        return QStringLiteral("No files loaded — add inventory files to begin");

    const int files = fileCount();
    QString text = QStringLiteral("%1 %2 loaded · ")
                       .arg(locale.toString(files), files == 1 ? QStringLiteral("file") : QStringLiteral("files"));
    text += QStringLiteral("%1 %2").arg(locale.toString(resultCount()),
                                        resultCount() == 1 ? QStringLiteral("result") : QStringLiteral("results"));
    if (skippedFiles_ > 0)
        text += QStringLiteral(" · %1 skipped").arg(locale.toString(skippedFiles_));
    if (ignoredLines_ > 0)
        text += QStringLiteral(" · %1 unreadable lines ignored").arg(locale.toString(ignoredLines_));
    return text;
}

QString InventoryStore::version() const { return QCoreApplication::applicationVersion(); }

// ---- theme and folders -----------------------------------------------------

void InventoryStore::setTheme(const QString &value)
{
    if (value == theme_ || value.isEmpty())
        return;
    theme_ = value;
    appSettings().setValue(QStringLiteral("ui/theme"), theme_);
    emit themeChanged();
}

void InventoryStore::setRosterCollapsed(bool value)
{
    if (value == rosterCollapsed_)
        return;
    rosterCollapsed_ = value;
    appSettings().setValue(QStringLiteral("ui/rosterCollapsed"), rosterCollapsed_);
    emit rosterCollapsedChanged();
}

int InventoryStore::shownCharacterCount() const
{
    const auto &all = roster_.characters();
    return static_cast<int>(std::count_if(all.begin(), all.end(), [](const auto &c) { return c->enabled; }));
}

QUrl InventoryStore::lastFolder() const
{
    if (!lastFolder_.isEmpty() && QDir(lastFolder_).exists())
        return QUrl::fromLocalFile(lastFolder_);
    const QString daybreak =
        QStringLiteral("C:/Users/Public/Daybreak Game Company/Installed Games/EverQuest");
    if (QDir(daybreak).exists())
        return QUrl::fromLocalFile(daybreak);
    return QUrl::fromLocalFile(QDir::homePath());
}

void InventoryStore::setLastFolder(const QString &folder)
{
    if (folder.isEmpty() || folder == lastFolder_)
        return;
    lastFolder_ = folder;
    appSettings().setValue(QStringLiteral("session/lastFolder"), lastFolder_);
    emit lastFolderChanged();
}

// ---- loading ---------------------------------------------------------------

void InventoryStore::addFolder(const QUrl &folder)
{
    const QString path = folder.toLocalFile();
    if (path.isEmpty())
        return;
    setLastFolder(path);
    startLoad([path] { return loadPicked(eq::pickNewestFiles(eq::scanFolder(path)), 0, false); });
}

void InventoryStore::addFiles(const QList<QUrl> &files)
{
    QStringList paths;
    for (const QUrl &url : files) {
        const QString path = url.toLocalFile();
        if (!path.isEmpty())
            paths << path;
    }
    if (paths.isEmpty())
        return;
    setLastFolder(QFileInfo(paths.first()).absolutePath());
    startLoad([paths] { return loadPaths(paths); });
}

void InventoryStore::restoreSession()
{
    const QStringList paths = appSettings().value(QStringLiteral("session/files")).toStringList();
    if (paths.isEmpty())
        return;
    restoring_ = true;
    startLoad([paths] { return loadPaths(paths); });
}

void InventoryStore::startLoad(std::function<LoadBatch()> job)
{
    auto watcher = std::make_unique<QFutureWatcher<std::shared_ptr<LoadBatch>>>();
    QFutureWatcher<std::shared_ptr<LoadBatch>> *raw = watcher.get();

    connect(raw, &QFutureWatcherBase::finished, this, [this, raw] {
        std::shared_ptr<LoadBatch> batch = raw->result();
        if (batch)
            mergeBatch(*batch);

        const auto it = std::find_if(watchers_.begin(), watchers_.end(),
                                     [raw](const auto &w) { return w.get() == raw; });
        if (it != watchers_.end()) {
            it->release();
            watchers_.erase(it);
            raw->deleteLater();
        }
        --pendingLoads_;
        emit busyChanged();
        emit statusChanged();
    });

    ++pendingLoads_;
    emit busyChanged();
    emit statusChanged();

    raw->setFuture(QtConcurrent::run([job = std::move(job)] {
        return std::make_shared<LoadBatch>(job());
    }));
    watchers_.push_back(std::move(watcher));
}

void InventoryStore::mergeBatch(LoadBatch &batch)
{
    // Rows point into characters that may be replaced below.
    results_.clear();

    for (std::unique_ptr<Character> &incoming : batch.characters) {
        const int row = roster_.indexOfKey(incoming->key());
        if (row < 0) {
            roster_.append(std::move(incoming));
            continue;
        }

        Character *existing = roster_.at(row);
        const bool takeInventory =
            !incoming->inventoryPath.isEmpty()
            && (batch.replaceExisting || existing->inventoryPath.isEmpty()
                || incoming->inventoryWrite > existing->inventoryWrite);
        const bool takeRealEstate =
            !incoming->realEstatePath.isEmpty()
            && (batch.replaceExisting || existing->realEstatePath.isEmpty()
                || incoming->realEstateWrite > existing->realEstateWrite);

        if (takeInventory) {
            existing->name = incoming->name;
            existing->inventoryPath = std::move(incoming->inventoryPath);
            existing->inventoryWrite = incoming->inventoryWrite;
            existing->inventoryItems = std::move(incoming->inventoryItems);
        }
        if (takeRealEstate) {
            existing->realEstatePath = std::move(incoming->realEstatePath);
            existing->realEstateWrite = incoming->realEstateWrite;
            existing->realEstateItems = std::move(incoming->realEstateItems);
        }
        roster_.refreshRow(row);
    }

    skippedFiles_ += batch.skippedFiles;
    ignoredLines_ += batch.ignoredLines;

    if (restoring_) {
        restoring_ = false;
        const QStringList disabled =
            appSettings().value(QStringLiteral("session/disabled")).toStringList();
        for (const QString &key : disabled)
            roster_.setEnabled(roster_.indexOfKey(key), false);
    }

    rebuildOptions();
    refresh();
    saveSession();
}

void InventoryStore::removeCharacter(int row)
{
    if (!roster_.at(row))
        return;
    results_.clear();
    roster_.remove(row);
    rebuildOptions();
    refresh();
    saveSession();
}

void InventoryStore::setCharacterEnabled(int row, bool enabled)
{
    roster_.setEnabled(row, enabled);
    refresh();
    saveSession();
}

void InventoryStore::showOnlyCharacter(int row)
{
    if (!roster_.at(row))
        return;
    for (int i = 0; i < roster_.count(); ++i)
        roster_.setEnabled(i, i == row);
    refresh();
    saveSession();
}

void InventoryStore::showAllCharacters()
{
    roster_.setAllEnabled();
    refresh();
    saveSession();
}

void InventoryStore::clearAll()
{
    results_.clear();
    roster_.clear();
    skippedFiles_ = 0;
    ignoredLines_ = 0;
    rebuildOptions();
    refresh();
    saveSession();
}

// ---- results ---------------------------------------------------------------

void InventoryStore::refresh()
{
    std::vector<ResultsModel::Row> rows;
    const QString needle = nameFilter_.trimmed();
    // Exact item ID match. Text that is not a positive number matches nothing.
    const QString idText = idFilter_.trimmed();
    bool idValid = false;
    const std::uint32_t wantedId = idText.isEmpty() ? 0 : idText.toUInt(&idValid);
    const auto mask = static_cast<std::uint32_t>(groupMask_);

    const auto matches = [&](const eq::Item &item) {
        if ((static_cast<std::uint32_t>(item.group) & mask) == 0)
            return false;
        if (!slotFilter_.isEmpty() && item.slot != slotFilter_)
            return false;
        if (!needle.isEmpty() && !item.name.contains(needle, Qt::CaseInsensitive))
            return false;
        if (!idText.isEmpty() && (!idValid || item.id != wantedId))
            return false;
        return true;
    };

    for (const auto &c : roster_.characters()) {
        if (!c->enabled)
            continue;
        if (!serverFilter_.isEmpty() && c->name.server.compare(serverFilter_, Qt::CaseInsensitive) != 0)
            continue;
        for (const eq::Item &item : c->inventoryItems)
            if (matches(item))
                rows.push_back({c.get(), &item});
        for (const eq::Item &item : c->realEstateItems)
            if (matches(item))
                rows.push_back({c.get(), &item});
    }

    ResultsModel::sortRows(rows, sortColumn_, sortAscending_);
    results_.setRows(std::move(rows));
    emit statusChanged();
}

void InventoryStore::rebuildOptions()
{
    std::set<QString, decltype([](const QString &a, const QString &b) {
                 return a.compare(b, Qt::CaseInsensitive) < 0;
             })> servers;
    std::map<QString, std::pair<int, int>> slotRanks;

    for (const auto &c : roster_.characters()) {
        servers.insert(c->name.server);
        for (const auto *items : {&c->inventoryItems, &c->realEstateItems}) {
            for (const eq::Item &item : *items) {
                if (!slotRanks.contains(item.slot))
                    slotRanks.emplace(item.slot, slotRank(item.slot, item.group));
            }
        }
    }

    servers_ = QStringList(servers.begin(), servers.end());

    std::vector<std::pair<std::pair<int, int>, QString>> ordered;
    ordered.reserve(slotRanks.size());
    for (const auto &[slot, rank] : slotRanks)
        ordered.emplace_back(rank, slot);
    std::sort(ordered.begin(), ordered.end());
    slots_.clear();
    for (const auto &entry : ordered)
        slots_ << entry.second;

    if (!serverFilter_.isEmpty() && !servers_.contains(serverFilter_, Qt::CaseInsensitive))
        serverFilter_.clear();
    if (!slotFilter_.isEmpty() && !slots_.contains(slotFilter_))
        slotFilter_.clear();

    emit optionsChanged();
    emit filtersChanged();
}

// ---- inspect ---------------------------------------------------------------

void InventoryStore::openItemAt(int row) const
{
    openItemId(results_.itemIdAt(row));
}

void InventoryStore::openItemId(quint32 id) const
{
    if (id == 0)
        return;
    QDesktopServices::openUrl(QUrl(kItemUrl + QString::number(id)));
}

void InventoryStore::copyText(const QString &text, bool announce)
{
    if (text.isEmpty())
        return;
    if (QClipboard *clipboard = QGuiApplication::clipboard())
        clipboard->setText(text);
    if (announce)
        emit copiedToClipboard(text);
}

// ---- session ---------------------------------------------------------------

void InventoryStore::saveSession() const
{
    if (restoring_)
        return;
    QStringList files;
    QStringList disabled;
    for (const auto &c : roster_.characters()) {
        if (!c->inventoryPath.isEmpty())
            files << c->inventoryPath;
        if (!c->realEstatePath.isEmpty())
            files << c->realEstatePath;
        if (!c->enabled)
            disabled << c->key();
    }
    QSettings settings = appSettings();
    settings.setValue(QStringLiteral("session/files"), files);
    settings.setValue(QStringLiteral("session/disabled"), disabled);
}
