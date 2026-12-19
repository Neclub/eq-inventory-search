#pragma once

#include "InventoryTypes.h"

#include <QStringList>

#include <map>
#include <optional>

namespace eq {

// Parses "Name_server-Inventory.txt", "Name_server-WIZ-Inventory.txt" and
// "Name_server-RealEstate.txt". Returns nothing for any other file name.
std::optional<DumpFileName> parseDumpFileName(const QString &fileName);

// Decodes UTF-8, falling back to Windows-1252 when the bytes are not valid UTF-8.
QString decodeDumpText(const QByteArray &bytes);

ParseResult parseInventoryText(const QString &text);
ParseResult parseRealEstateText(const QString &text, const QString &character);

ParseResult parseInventoryFile(const QString &path);
ParseResult parseRealEstateFile(const QString &path, const QString &character);

// The files chosen for one character.
struct CharacterFiles {
    DumpFileName name;           // character, server, persona of the inventory dump
    std::optional<DumpFile> inventory;
    std::optional<DumpFile> realEstate;
};

// Keeps the newest inventory and the newest real-estate file per character,
// judged by last-write time. Keyed by DumpFileName::key().
std::map<QString, CharacterFiles> pickNewestFiles(const std::vector<DumpFile> &files);

// Lists dump files in the folder root (subfolders are ignored).
std::vector<DumpFile> scanFolder(const QString &folder);

// Builds a DumpFile for one path, or nothing if the name is not a dump name.
std::optional<DumpFile> describeFile(const QString &path);

} // namespace eq
