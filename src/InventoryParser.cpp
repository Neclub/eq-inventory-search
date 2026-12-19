#include "InventoryParser.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QRegularExpression>
#include <QStringDecoder>

namespace eq {

namespace {

const QRegularExpression &fileNamePattern()
{
    static const QRegularExpression re(
        QStringLiteral(R"(^([^_]+)_([^-]+)(?:-([A-Za-z]{2,4}))?-(Inventory|RealEstate)\.txt$)"),
        QRegularExpression::CaseInsensitiveOption);
    return re;
}

// Windows-1252 code points for bytes 0x80-0x9F; every other byte maps to itself.
constexpr char16_t kCp1252High[32] = {
    0x20AC, 0x0081, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021,
    0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x008D, 0x017D, 0x008F,
    0x0090, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
    0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x009D, 0x017E, 0x0178,
};

QString decodeCp1252(const QByteArray &bytes)
{
    QString out;
    out.resize(bytes.size());
    QChar *dst = out.data();
    for (const char c : bytes) {
        const auto b = static_cast<unsigned char>(c);
        *dst++ = (b >= 0x80 && b <= 0x9F) ? QChar(kCp1252High[b - 0x80]) : QChar(b);
    }
    return out;
}

bool toUInt(QStringView text, std::uint32_t &value)
{
    bool ok = false;
    const uint v = text.trimmed().toUInt(&ok);
    if (ok)
        value = v;
    return ok;
}

QString topLevelSlot(QStringView location)
{
    const qsizetype dash = location.indexOf(u'-');
    return (dash < 0 ? location : location.left(dash)).trimmed().toString();
}

Group groupForSlot(QStringView slot)
{
    if (slot.startsWith(u"SharedBank", Qt::CaseInsensitive))
        return Group::SharedBank;
    if (slot.startsWith(u"Bank", Qt::CaseInsensitive))
        return Group::Bank;
    if (slot.startsWith(u"General", Qt::CaseInsensitive))
        return Group::Bags;
    return Group::Equipped;
}

bool isEmptyEntry(QStringView name, std::uint32_t id)
{
    return id == 0 || name.compare(u"Empty", Qt::CaseInsensitive) == 0;
}

template <typename LineFn>
void forEachLine(const QString &text, LineFn &&fn)
{
    const QStringView all(text);
    qsizetype start = 0;
    while (start < all.size()) {
        qsizetype end = all.indexOf(u'\n', start);
        if (end < 0)
            end = all.size();
        QStringView line = all.mid(start, end - start);
        if (line.endsWith(u'\r'))
            line.chop(1);
        fn(line);
        start = end + 1;
    }
}

ParseResult readFailure()
{
    ParseResult r;
    r.readFailed = true;
    return r;
}

std::optional<QString> readText(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return std::nullopt;
    return decodeDumpText(file.readAll());
}

} // namespace

std::optional<DumpFileName> parseDumpFileName(const QString &fileName)
{
    const QRegularExpressionMatch m = fileNamePattern().match(fileName);
    if (!m.hasMatch())
        return std::nullopt;

    DumpFileName name;
    name.character = m.captured(1);
    name.server = m.captured(2);
    name.kind = m.captured(4).compare(u"RealEstate", Qt::CaseInsensitive) == 0
                    ? FileKind::RealEstate
                    : FileKind::Inventory;
    if (name.kind == FileKind::Inventory)
        name.persona = m.captured(3).toUpper();
    return name;
}

QString decodeDumpText(const QByteArray &bytes)
{
    QStringDecoder utf8(QStringDecoder::Utf8);
    QString text = utf8.decode(bytes);
    if (!utf8.hasError())
        return text;
    return decodeCp1252(bytes);
}

ParseResult parseInventoryText(const QString &text)
{
    enum class Block { Grid, KeyRing };

    ParseResult result;
    Block block = Block::Grid;

    forEachLine(text, [&](QStringView line) {
        if (line.trimmed().isEmpty())
            return;

        const QList<QStringView> f = line.split(u'\t');
        const QStringView first = f[0].trimmed();

        if (first == u"Location" && f.size() > 1 && f[1].trimmed() == u"Name") {
            block = Block::Grid;
            return;
        }
        if (first.compare(u"KeyRing", Qt::CaseInsensitive) == 0) {
            block = Block::KeyRing;
            return;
        }
        if (f.size() < 3) {
            ++result.skippedLines;
            return;
        }

        const QStringView name = f[1].trimmed();
        std::uint32_t id = 0;
        if (!toUInt(f[2], id)) {
            ++result.skippedLines;
            return;
        }
        if (isEmptyEntry(name, id))
            return;

        Item item;
        item.name = name.toString();
        item.id = id;

        if (block == Block::Grid) {
            std::uint32_t qty = 1;
            if (f.size() > 3 && !toUInt(f[3], qty))
                qty = 1;
            item.qty = qty;
            item.location = first.toString();
            item.slot = topLevelSlot(first);
            item.group = groupForSlot(item.slot);
        } else if (first == u"Equipment" || first.startsWith(u"Equipment-")) {
            item.qty = 1;
            item.slot = QStringLiteral("Equipment");
            item.group = Group::GearList;
            item.location = first == u"Equipment"
                                ? QStringLiteral("Gear list")
                                : QStringLiteral("Gear list - ") + first.mid(10).toString();
        } else {
            item.qty = 1;
            item.slot = first.toString();
            item.group = Group::KeyRing;
            const bool active = f.size() > 3 && f[3].trimmed().compare(u"STAT", Qt::CaseInsensitive) == 0;
            item.location = active ? item.slot + QStringLiteral(" (active)") : item.slot;
        }

        result.items.push_back(std::move(item));
    });

    return result;
}

ParseResult parseRealEstateText(const QString &text, const QString &character)
{
    ParseResult result;

    forEachLine(text, [&](QStringView line) {
        if (line.trimmed().isEmpty())
            return;

        const QList<QStringView> f = line.split(u'\t');
        if (f[0].trimmed() == u"RealEstateLocation")
            return;
        if (f.size() < 6) {
            ++result.skippedLines;
            return;
        }

        const QStringView placeLocation = f[0].trimmed();
        const QStringView placeName = f[1].trimmed();
        const QStringView itemName = f[2].trimmed();
        const QStringView owner = f[3].trimmed();
        const QStringView status = f[4].trimmed();

        std::uint32_t id = 0;
        if (!toUInt(f[5], id)) {
            ++result.skippedLines;
            return;
        }
        if (isEmptyEntry(itemName, id))
            return;

        std::uint32_t qty = 1;
        if (f.size() > 6 && !toUInt(f[6], qty))
            qty = 1;

        Item item;
        item.name = itemName.toString();
        item.id = id;
        item.qty = qty == 0 ? 1 : qty;
        item.group = Group::RealEstate;
        item.slot = placeName.isEmpty() ? QStringLiteral("Real Estate") : placeName.toString();

        QString location = placeName.toString();
        if (!placeLocation.isEmpty())
            location += (location.isEmpty() ? QString() : QStringLiteral(" / ")) + placeLocation.toString();
        if (!owner.isEmpty() && owner.compare(character, Qt::CaseInsensitive) != 0)
            location += QStringLiteral(" (owner: ") + owner.toString() + u')';
        if (!status.isEmpty())
            location += QStringLiteral(" · ") + status.toString();
        item.location = location;

        result.items.push_back(std::move(item));
    });

    return result;
}

ParseResult parseInventoryFile(const QString &path)
{
    const std::optional<QString> text = readText(path);
    return text ? parseInventoryText(*text) : readFailure();
}

ParseResult parseRealEstateFile(const QString &path, const QString &character)
{
    const std::optional<QString> text = readText(path);
    return text ? parseRealEstateText(*text, character) : readFailure();
}

std::map<QString, CharacterFiles> pickNewestFiles(const std::vector<DumpFile> &files)
{
    std::map<QString, CharacterFiles> picked;
    for (const DumpFile &file : files) {
        CharacterFiles &entry = picked[file.name.key()];
        std::optional<DumpFile> &slot =
            file.name.kind == FileKind::Inventory ? entry.inventory : entry.realEstate;
        if (!slot || file.lastWrite > slot->lastWrite)
            slot = file;
    }
    for (auto &[key, entry] : picked)
        entry.name = entry.inventory ? entry.inventory->name : entry.realEstate->name;
    return picked;
}

std::optional<DumpFile> describeFile(const QString &path)
{
    const QFileInfo info(path);
    std::optional<DumpFileName> name = parseDumpFileName(info.fileName());
    if (!name || !info.isFile())
        return std::nullopt;
    return DumpFile{info.absoluteFilePath(), std::move(*name), info.lastModified()};
}

std::vector<DumpFile> scanFolder(const QString &folder)
{
    std::vector<DumpFile> files;
    const QDir dir(folder);
    const QFileInfoList entries = dir.entryInfoList(
        {QStringLiteral("*-Inventory.txt"), QStringLiteral("*-RealEstate.txt")},
        QDir::Files | QDir::Readable);
    for (const QFileInfo &info : entries) {
        if (std::optional<DumpFile> file = describeFile(info.absoluteFilePath()))
            files.push_back(std::move(*file));
    }
    return files;
}

} // namespace eq
