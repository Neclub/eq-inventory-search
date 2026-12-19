#include "RosterModel.h"

#include <algorithm>

int RosterModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : count();
}

QVariant RosterModel::data(const QModelIndex &index, int role) const
{
    const Character *c = at(index.row());
    if (!c || index.column() != 0)
        return {};

    switch (role) {
    case Qt::DisplayRole:
    case NameRole: return c->name.character;
    case ServerRole: return c->name.server;
    case PersonaRole: return c->name.persona;
    case EnabledRole: return c->enabled;
    case ItemCountRole: return static_cast<int>(c->itemCount());
    case HasInventoryRole: return !c->inventoryPath.isEmpty();
    case HasRealEstateRole: return !c->realEstatePath.isEmpty();
    default: return {};
    }
}

QHash<int, QByteArray> RosterModel::roleNames() const
{
    return {
        {NameRole, "name"},
        {ServerRole, "server"},
        {PersonaRole, "persona"},
        {EnabledRole, "included"},
        {ItemCountRole, "itemCount"},
        {HasInventoryRole, "hasInventory"},
        {HasRealEstateRole, "hasRealEstate"},
    };
}

Character *RosterModel::at(int row) const
{
    if (row < 0 || row >= count())
        return nullptr;
    return characters_[static_cast<std::size_t>(row)].get();
}

int RosterModel::indexOfKey(const QString &key) const
{
    for (int i = 0; i < count(); ++i) {
        if (characters_[static_cast<std::size_t>(i)]->key() == key)
            return i;
    }
    return -1;
}

void RosterModel::append(std::unique_ptr<Character> character)
{
    // Keep the roster alphabetical so the list reads like a guild roster.
    const auto pos = std::lower_bound(
        characters_.begin(), characters_.end(), character,
        [](const std::unique_ptr<Character> &a, const std::unique_ptr<Character> &b) {
            return a->name.character.compare(b->name.character, Qt::CaseInsensitive) < 0;
        });
    const int row = static_cast<int>(pos - characters_.begin());
    beginInsertRows({}, row, row);
    characters_.insert(pos, std::move(character));
    endInsertRows();
    emit countChanged();
}

void RosterModel::refreshRow(int row)
{
    if (!at(row))
        return;
    const QModelIndex idx = index(row);
    emit dataChanged(idx, idx);
}

void RosterModel::remove(int row)
{
    if (!at(row))
        return;
    beginRemoveRows({}, row, row);
    characters_.erase(characters_.begin() + row);
    endRemoveRows();
    emit countChanged();
}

void RosterModel::clear()
{
    if (characters_.empty())
        return;
    beginResetModel();
    characters_.clear();
    endResetModel();
    emit countChanged();
}

void RosterModel::setEnabled(int row, bool enabled)
{
    Character *c = at(row);
    if (!c || c->enabled == enabled)
        return;
    c->enabled = enabled;
    const QModelIndex idx = index(row);
    emit dataChanged(idx, idx, {EnabledRole});
}

void RosterModel::setAllEnabled()
{
    for (int i = 0; i < count(); ++i)
        setEnabled(i, true);
}
