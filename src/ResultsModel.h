#pragma once

#include "RosterModel.h"

#include <QAbstractTableModel>

#include <vector>

// The filtered, sorted rows shown in the results table. Rows point into the
// roster's characters, so the store clears this model before it destroys or
// replaces any character.
class ResultsModel : public QAbstractTableModel {
    Q_OBJECT

public:
    enum Column { CharacterColumn, NameColumn, QtyColumn, LocationColumn, IdColumn, ColumnCount };
    enum Role { ItemIdRole = Qt::UserRole + 1 };

    struct Row {
        const Character *character = nullptr;
        const eq::Item *item = nullptr;
    };

    using QAbstractTableModel::QAbstractTableModel;

    int rowCount(const QModelIndex &parent = {}) const override;
    int columnCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QVariant headerData(int section, Qt::Orientation orientation, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void setRows(std::vector<Row> rows);
    void clear();

    // Sorts in place. Ties fall back to character, then item name.
    static void sortRows(std::vector<Row> &rows, int column, bool ascending);

    std::uint32_t itemIdAt(int row) const;
    int size() const { return static_cast<int>(rows_.size()); }

private:
    std::vector<Row> rows_;
};
