#include "ResultsModel.h"

#include <algorithm>

namespace {

// Case-insensitive compare that orders "Bank2" before "Bank10".
int naturalCompare(const QString &a, const QString &b)
{
    const qsizetype na = a.size();
    const qsizetype nb = b.size();
    qsizetype i = 0;
    qsizetype j = 0;
    while (i < na && j < nb) {
        const QChar ca = a.at(i);
        const QChar cb = b.at(j);
        if (ca.isDigit() && cb.isDigit()) {
            qsizetype ei = i;
            qsizetype ej = j;
            while (ei < na && a.at(ei).isDigit())
                ++ei;
            while (ej < nb && b.at(ej).isDigit())
                ++ej;
            // Strip leading zeros, then the longer run is the larger number.
            qsizetype si = i;
            qsizetype sj = j;
            while (si + 1 < ei && a.at(si) == u'0')
                ++si;
            while (sj + 1 < ej && b.at(sj) == u'0')
                ++sj;
            if (ei - si != ej - sj)
                return (ei - si) < (ej - sj) ? -1 : 1;
            for (; si < ei; ++si, ++sj) {
                if (a.at(si) != b.at(sj))
                    return a.at(si) < b.at(sj) ? -1 : 1;
            }
            i = ei;
            j = ej;
            continue;
        }
        const QChar la = ca.toCaseFolded();
        const QChar lb = cb.toCaseFolded();
        if (la != lb)
            return la < lb ? -1 : 1;
        ++i;
        ++j;
    }
    if (i < na)
        return 1;
    if (j < nb)
        return -1;
    return 0;
}

int compareColumn(const ResultsModel::Row &a, const ResultsModel::Row &b, int column)
{
    switch (column) {
    case ResultsModel::CharacterColumn:
        return naturalCompare(a.character->name.character, b.character->name.character);
    case ResultsModel::NameColumn:
        return naturalCompare(a.item->name, b.item->name);
    case ResultsModel::LocationColumn:
        return naturalCompare(a.item->location, b.item->location);
    case ResultsModel::QtyColumn:
        return a.item->qty == b.item->qty ? 0 : (a.item->qty < b.item->qty ? -1 : 1);
    case ResultsModel::IdColumn:
        return a.item->id == b.item->id ? 0 : (a.item->id < b.item->id ? -1 : 1);
    default:
        return 0;
    }
}

} // namespace

int ResultsModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : size();
}

int ResultsModel::columnCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : ColumnCount;
}

QVariant ResultsModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= size())
        return {};
    const Row &row = rows_[static_cast<std::size_t>(index.row())];

    switch (role) {
    case Qt::DisplayRole:
        switch (index.column()) {
        case CharacterColumn: return row.character->name.character;
        case NameColumn: return row.item->name;
        case LocationColumn: return row.item->location;
        case QtyColumn: return row.item->qty;
        case IdColumn: return row.item->id;
        default: return {};
        }
    case ItemIdRole: return row.item->id;
    default: return {};
    }
}

QVariant ResultsModel::headerData(int section, Qt::Orientation orientation, int role) const
{
    if (orientation != Qt::Horizontal || role != Qt::DisplayRole)
        return {};
    switch (section) {
    case CharacterColumn: return QStringLiteral("Character");
    case NameColumn: return QStringLiteral("Item Name");
    case LocationColumn: return QStringLiteral("Location");
    case QtyColumn: return QStringLiteral("Qty");
    case IdColumn: return QStringLiteral("Item ID");
    default: return {};
    }
}

QHash<int, QByteArray> ResultsModel::roleNames() const
{
    return {
        {Qt::DisplayRole, "display"},
        {ItemIdRole, "itemId"},
    };
}

void ResultsModel::setRows(std::vector<Row> rows)
{
    beginResetModel();
    rows_ = std::move(rows);
    endResetModel();
}

void ResultsModel::clear()
{
    if (rows_.empty())
        return;
    beginResetModel();
    rows_.clear();
    rows_.shrink_to_fit();
    endResetModel();
}

void ResultsModel::sortRows(std::vector<Row> &rows, int column, bool ascending)
{
    std::stable_sort(rows.begin(), rows.end(), [column, ascending](const Row &a, const Row &b) {
        int c = compareColumn(a, b, column);
        if (c == 0 && column != CharacterColumn)
            c = compareColumn(a, b, CharacterColumn);
        if (c == 0 && column != NameColumn)
            c = compareColumn(a, b, NameColumn);
        if (c == 0)
            c = compareColumn(a, b, LocationColumn);
        return ascending ? c < 0 : c > 0;
    });
}

std::uint32_t ResultsModel::itemIdAt(int row) const
{
    if (row < 0 || row >= size())
        return 0;
    return rows_[static_cast<std::size_t>(row)].item->id;
}
