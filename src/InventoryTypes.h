#pragma once

#include <QDateTime>
#include <QString>

#include <cstdint>
#include <vector>

namespace eq {

// Which location chip an item belongs to. Values are bit flags so a filter
// can hold any combination.
enum class Group : std::uint8_t {
    Equipped   = 1 << 0,
    Bags       = 1 << 1,
    Bank       = 1 << 2,
    SharedBank = 1 << 3,
    KeyRing    = 1 << 4,
    RealEstate = 1 << 5,
    GearList   = 1 << 6,
};

constexpr std::uint32_t kAllGroupsExceptGearList = 0x3F;

struct Item {
    QString name;
    QString location;   // what the Location column shows
    QString slot;       // top-level place, used by the Slot filter
    std::uint32_t id = 0;
    std::uint32_t qty = 0;
    Group group = Group::Equipped;
};

enum class FileKind : std::uint8_t { Inventory, RealEstate };

struct DumpFileName {
    QString character;
    QString server;
    QString persona;    // class token such as "WIZ", empty for the main dump
    FileKind kind = FileKind::Inventory;

    // Case-insensitive identity of a character: one per character + server.
    QString key() const { return character.toLower() + u'_' + server.toLower(); }
};

struct DumpFile {
    QString path;
    DumpFileName name;
    QDateTime lastWrite;
};

struct ParseResult {
    std::vector<Item> items;
    int skippedLines = 0;   // malformed lines that were ignored
    bool readFailed = false;
};

} // namespace eq
