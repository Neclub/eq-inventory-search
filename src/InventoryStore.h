#pragma once

#include "ResultsModel.h"
#include "RosterModel.h"

#include <QFutureWatcher>
#include <QObject>
#include <QStringList>
#include <QTimer>
#include <QUrl>

#include <functional>
#include <memory>
#include <vector>

// Everything the QML screens read or call: loading, filters, sort,
// inspect, and session restore.
class InventoryStore : public QObject {
    Q_OBJECT

    Q_PROPERTY(RosterModel *roster READ roster CONSTANT)
    Q_PROPERTY(ResultsModel *results READ results CONSTANT)

    Q_PROPERTY(QString nameFilter READ nameFilter WRITE setNameFilter NOTIFY filtersChanged)
    Q_PROPERTY(QString idFilter READ idFilter WRITE setIdFilter NOTIFY filtersChanged)
    Q_PROPERTY(QString serverFilter READ serverFilter WRITE setServerFilter NOTIFY filtersChanged)
    Q_PROPERTY(QString slotFilter READ slotFilter WRITE setSlotFilter NOTIFY filtersChanged)
    Q_PROPERTY(int groupMask READ groupMask WRITE setGroupMask NOTIFY filtersChanged)

    Q_PROPERTY(QStringList servers READ servers NOTIFY optionsChanged)
    Q_PROPERTY(QStringList slotOptions READ slotOptions NOTIFY optionsChanged)

    Q_PROPERTY(int sortColumn READ sortColumn NOTIFY sortChanged)
    Q_PROPERTY(bool sortAscending READ sortAscending NOTIFY sortChanged)

    Q_PROPERTY(int fileCount READ fileCount NOTIFY statusChanged)
    Q_PROPERTY(int resultCount READ resultCount NOTIFY statusChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY statusChanged)
    Q_PROPERTY(bool statusOk READ statusOk NOTIFY statusChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

    Q_PROPERTY(QString theme READ theme WRITE setTheme NOTIFY themeChanged)
    Q_PROPERTY(bool rosterCollapsed READ rosterCollapsed WRITE setRosterCollapsed NOTIFY rosterCollapsedChanged)
    Q_PROPERTY(int shownCharacterCount READ shownCharacterCount NOTIFY statusChanged)
    Q_PROPERTY(bool reduceMotion READ reduceMotion CONSTANT)
    Q_PROPERTY(QString version READ version CONSTANT)
    Q_PROPERTY(QUrl lastFolder READ lastFolder NOTIFY lastFolderChanged)

public:
    explicit InventoryStore(QObject *parent = nullptr);
    ~InventoryStore() override;

    RosterModel *roster() { return &roster_; }
    ResultsModel *results() { return &results_; }

    QString nameFilter() const { return nameFilter_; }
    void setNameFilter(const QString &value);
    QString idFilter() const { return idFilter_; }
    void setIdFilter(const QString &value);
    QString serverFilter() const { return serverFilter_; }
    void setServerFilter(const QString &value);
    QString slotFilter() const { return slotFilter_; }
    void setSlotFilter(const QString &value);
    int groupMask() const { return groupMask_; }
    void setGroupMask(int value);

    QStringList servers() const { return servers_; }
    QStringList slotOptions() const { return slots_; }

    int sortColumn() const { return sortColumn_; }
    bool sortAscending() const { return sortAscending_; }

    int fileCount() const;
    int resultCount() const { return results_.size(); }
    QString statusText() const;
    bool statusOk() const { return skippedFiles_ == 0 && ignoredLines_ == 0; }
    bool busy() const { return pendingLoads_ > 0; }

    QString theme() const { return theme_; }
    void setTheme(const QString &value);
    bool rosterCollapsed() const { return rosterCollapsed_; }
    void setRosterCollapsed(bool value);
    int shownCharacterCount() const;
    bool reduceMotion() const { return reduceMotion_; }
    QString version() const;
    QUrl lastFolder() const;

    Q_INVOKABLE void addFolder(const QUrl &folder);
    Q_INVOKABLE void addFiles(const QList<QUrl> &files);
    Q_INVOKABLE void removeCharacter(int row);
    Q_INVOKABLE void setCharacterEnabled(int row, bool enabled);
    Q_INVOKABLE void showOnlyCharacter(int row);
    Q_INVOKABLE void showAllCharacters();
    Q_INVOKABLE void clearAll();
    Q_INVOKABLE void resetFilters();
    Q_INVOKABLE void findItems();
    Q_INVOKABLE void sortBy(int column);
    Q_INVOKABLE void toggleGroup(int flag);
    Q_INVOKABLE void openItemAt(int row) const;
    Q_INVOKABLE void openItemId(quint32 id) const;
    // Puts text on the clipboard (used to paste an item name into the in-game search).
    // announce = false skips the "Copied" pill in the results (used by dialogs with their own feedback).
    Q_INVOKABLE void copyText(const QString &text, bool announce = true);
    Q_INVOKABLE void restoreSession();

signals:
    void copiedToClipboard(const QString &text);
    void filtersChanged();
    void optionsChanged();
    void sortChanged();
    void statusChanged();
    void busyChanged();
    void themeChanged();
    void rosterCollapsedChanged();
    void lastFolderChanged();

public:
    // Result of a background load, handed back to the GUI thread.
    struct LoadBatch {
        std::vector<std::unique_ptr<Character>> characters;
        int skippedFiles = 0;
        int ignoredLines = 0;
        bool replaceExisting = false;   // hand-picked files win even when older
    };

private:
    void startLoad(std::function<LoadBatch()> job);
    void mergeBatch(LoadBatch &batch);
    void refresh();
    void rebuildOptions();
    void saveSession() const;
    void setLastFolder(const QString &folder);

    RosterModel roster_;
    ResultsModel results_;

    QString nameFilter_;
    QString idFilter_;
    QString serverFilter_;
    QString slotFilter_;
    int groupMask_;

    QStringList servers_;
    QStringList slots_;

    int sortColumn_ = ResultsModel::CharacterColumn;
    bool sortAscending_ = true;

    int skippedFiles_ = 0;
    int ignoredLines_ = 0;
    int pendingLoads_ = 0;
    bool restoring_ = false;

    QString theme_;
    bool rosterCollapsed_ = false;
    QString lastFolder_;
    bool reduceMotion_ = false;

    QTimer nameDebounce_;
    std::vector<std::unique_ptr<QFutureWatcher<std::shared_ptr<LoadBatch>>>> watchers_;
};
