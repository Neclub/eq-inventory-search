#pragma once

#include "InventoryTypes.h"

#include <QAbstractListModel>

#include <memory>
#include <vector>

// One loaded character: their newest inventory dump and, optionally,
// their real-estate dump.
struct Character {
    eq::DumpFileName name;
    QString inventoryPath;
    QString realEstatePath;
    QDateTime inventoryWrite;
    QDateTime realEstateWrite;
    std::vector<eq::Item> inventoryItems;
    std::vector<eq::Item> realEstateItems;
    bool enabled = true;

    QString key() const { return name.key(); }
    QString label() const { return name.character + QStringLiteral(" (") + name.server + u')'; }
    std::size_t itemCount() const { return inventoryItems.size() + realEstateItems.size(); }
};

// Owns the loaded characters. Characters are heap-allocated so pointers to
// them stay valid while rows are inserted or removed around them.
class RosterModel : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int count READ count NOTIFY countChanged)

public:
    enum Role {
        NameRole = Qt::UserRole + 1,
        ServerRole,
        PersonaRole,
        EnabledRole,
        ItemCountRole,
        HasInventoryRole,
        HasRealEstateRole,
    };

    using QAbstractListModel::QAbstractListModel;

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    int count() const { return static_cast<int>(characters_.size()); }
    const std::vector<std::unique_ptr<Character>> &characters() const { return characters_; }

    Character *at(int row) const;
    int indexOfKey(const QString &key) const;

    void append(std::unique_ptr<Character> character);
    void refreshRow(int row);
    void remove(int row);
    void clear();
    void setEnabled(int row, bool enabled);
    void setAllEnabled();

signals:
    void countChanged();

private:
    std::vector<std::unique_ptr<Character>> characters_;
};
