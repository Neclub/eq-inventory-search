#include "InventoryParser.h"
#include "UpdateRelease.h"

#include <QDir>
#include <QTest>

#include <algorithm>
#include <set>

using namespace eq;

namespace {

QString sampleDir() { return QStringLiteral(SAMPLE_DIR); }

QString samplePath(const char *fileName)
{
    return QDir(sampleDir()).filePath(QString::fromUtf8(fileName));
}

// Lets the JSON in the tests use 'single quotes' instead of escaped double quotes.
QByteArray json(const char *text)
{
    QByteArray bytes(text);
    bytes.replace('\'', '"');
    return bytes;
}

bool hasSamples() { return QDir(sampleDir()).exists(); }

std::size_t countGroup(const ParseResult &r, Group g)
{
    return static_cast<std::size_t>(
        std::count_if(r.items.begin(), r.items.end(), [g](const Item &i) { return i.group == g; }));
}

const Item *findItem(const ParseResult &r, const QString &name)
{
    const auto it = std::find_if(r.items.begin(), r.items.end(),
                                 [&](const Item &i) { return i.name == name; });
    return it == r.items.end() ? nullptr : &*it;
}

} // namespace

class ParserTests : public QObject {
    Q_OBJECT

private slots:
    void fileNames()
    {
        auto main = parseDumpFileName(QStringLiteral("Neclub_xegony-Inventory.txt"));
        QVERIFY(main);
        QCOMPARE(main->character, QStringLiteral("Neclub"));
        QCOMPARE(main->server, QStringLiteral("xegony"));
        QVERIFY(main->persona.isEmpty());
        QCOMPARE(main->kind, FileKind::Inventory);

        auto persona = parseDumpFileName(QStringLiteral("Stablub_bristle-ROG-Inventory.txt"));
        QVERIFY(persona);
        QCOMPARE(persona->persona, QStringLiteral("ROG"));
        QCOMPARE(persona->key(), QStringLiteral("stablub_bristle"));

        auto house = parseDumpFileName(QStringLiteral("Deflub_bristle-RealEstate.txt"));
        QVERIFY(house);
        QCOMPARE(house->kind, FileKind::RealEstate);

        QVERIFY(!parseDumpFileName(QStringLiteral("eqlog_Neclub_xegony.txt")));
        QVERIFY(!parseDumpFileName(QStringLiteral("Neclub_xegony-Achievements.txt")));
        QVERIFY(!parseDumpFileName(QStringLiteral("Neclub-Inventory.txt")));

        // Same character on two servers stays two characters.
        QVERIFY(parseDumpFileName(QStringLiteral("Bob_bristle-Inventory.txt"))->key()
                != parseDumpFileName(QStringLiteral("Bob_xegony-Inventory.txt"))->key());
        // Case does not split a character.
        QCOMPARE(parseDumpFileName(QStringLiteral("BOB_Bristle-Inventory.txt"))->key(),
                 parseDumpFileName(QStringLiteral("bob_bristle-inventory.txt"))->key());
    }

    void sampleInventoryBlocks()
    {
        if (!hasSamples())
            QSKIP("Sample dumps in Design INFO are not present");

        const ParseResult r = parseInventoryFile(samplePath("Neclub_xegony-Inventory.txt"));
        QVERIFY(!r.readFailed);
        QCOMPARE(r.skippedLines, 0);
        QVERIFY(!r.items.empty());

        for (const Item &item : r.items) {
            QVERIFY2(item.id != 0, qPrintable(item.location));
            QVERIFY2(item.name != QStringLiteral("Empty"), qPrintable(item.location));
            QVERIFY(item.qty >= 1);
        }

        const Item &first = r.items.front();
        QCOMPARE(first.name, QStringLiteral("Defender's Charm of Rebellion"));
        QCOMPARE(first.location, QStringLiteral("Charm"));
        QCOMPARE(first.id, 173940u);
        QCOMPARE(first.group, Group::Equipped);

        const Item *dust = findItem(r, QStringLiteral("Crushed Diamond Dust"));
        QVERIFY(dust);
        QCOMPARE(dust->qty, 189u);
        QCOMPARE(dust->slot, QStringLiteral("General 1"));
        QCOMPARE(dust->group, Group::Bags);

        QVERIFY(countGroup(r, Group::Bank) > 0);
        QVERIFY(countGroup(r, Group::SharedBank) > 0);
        QVERIFY(countGroup(r, Group::KeyRing) > 0);
        QVERIFY(countGroup(r, Group::GearList) > 0);

        const Item *hawk = findItem(r, QStringLiteral("Radiant Hawk Harness"));
        QVERIFY(hawk);
        QCOMPARE(hawk->group, Group::KeyRing);
        QCOMPARE(hawk->location, QStringLiteral("Mount (active)"));
        QCOMPARE(hawk->qty, 1u);

        const Item *carpet = findItem(r, QStringLiteral("Efreeti Carpet"));
        QVERIFY(carpet);
        QCOMPARE(carpet->location, QStringLiteral("Mount"));

        const auto augment = std::find_if(r.items.begin(), r.items.end(), [](const Item &i) {
            return i.group == Group::GearList && i.location.startsWith(QStringLiteral("Gear list - "));
        });
        QVERIFY(augment != r.items.end());
        QCOMPARE(augment->slot, QStringLiteral("Equipment"));
    }

    void everySampleParsesCleanly()
    {
        if (!hasSamples())
            QSKIP("Sample dumps in Design INFO are not present");

        for (const DumpFile &file : scanFolder(sampleDir())) {
            const ParseResult r = file.name.kind == FileKind::Inventory
                                      ? parseInventoryFile(file.path)
                                      : parseRealEstateFile(file.path, file.name.character);
            QVERIFY2(!r.readFailed, qPrintable(file.path));
            QVERIFY2(r.skippedLines == 0, qPrintable(file.path));
        }
    }

    void sampleRealEstateHeaderOnly()
    {
        if (!hasSamples())
            QSKIP("Sample dumps in Design INFO are not present");

        const ParseResult r = parseRealEstateFile(samplePath("Deflub_bristle-RealEstate.txt"),
                                                  QStringLiteral("Deflub"));
        QVERIFY(!r.readFailed);
        QCOMPARE(r.skippedLines, 0);
        QVERIFY(r.items.empty());
    }

    void realEstateRows()
    {
        const QString text = QStringLiteral(
            "RealEstateLocation\tRealEstateName\tItemName\tItemOwner\tStatus\tID\tCount\n"
            "Plot 12\tNeriak Manor\tGolden Chair\tDeflub\t\t12345\t2\n"
            "Plot 12\tNeriak Manor\tSilver Lamp\tNeclub\tPlaced\t54321\t1\n"
            "Plot 12\tNeriak Manor\tEmpty\t\t\t0\t0\n");
        const ParseResult r = parseRealEstateText(text, QStringLiteral("Deflub"));
        QCOMPARE(r.items.size(), std::size_t(2));
        QCOMPARE(r.items[0].location, QStringLiteral("Neriak Manor / Plot 12"));
        QCOMPARE(r.items[0].qty, 2u);
        QCOMPARE(r.items[0].group, Group::RealEstate);
        QCOMPARE(r.items[0].slot, QStringLiteral("Neriak Manor"));
        QCOMPARE(r.items[1].location,
                 QStringLiteral("Neriak Manor / Plot 12 (owner: Neclub) · Placed"));
    }

    void malformedLinesAreCounted()
    {
        const QString text = QStringLiteral(
            "Location\tName\tID\tCount\tSlots\n"
            "Charm\tGood Charm\t100\t1\t6\n"
            "garbage line\n"
            "Ear\tBad Id\tabc\t1\t6\n"
            "\n");
        const ParseResult r = parseInventoryText(text);
        QCOMPARE(r.items.size(), std::size_t(1));
        QCOMPARE(r.skippedLines, 2);
    }

    void newestFileWins()
    {
        const QDateTime old = QDateTime(QDate(2026, 1, 1), QTime(8, 0));
        const QDateTime fresh = old.addDays(3);
        auto make = [](const char *fileName, const QDateTime &when) {
            return DumpFile{QString::fromUtf8(fileName),
                            *parseDumpFileName(QString::fromUtf8(fileName)), when};
        };

        const std::vector<DumpFile> files = {
            make("Stablub_bristle-Inventory.txt", old),
            make("Stablub_bristle-ROG-Inventory.txt", fresh),
            make("Stablub_bristle-MNK-Inventory.txt", old.addDays(1)),
            make("Deflub_bristle-RealEstate.txt", old),
            make("Stablub_bristle-RealEstate.txt", old),
        };

        const auto picked = pickNewestFiles(files);
        QCOMPARE(picked.size(), std::size_t(2));

        const CharacterFiles &stab = picked.at(QStringLiteral("stablub_bristle"));
        QVERIFY(stab.inventory);
        QCOMPARE(stab.inventory->path, QStringLiteral("Stablub_bristle-ROG-Inventory.txt"));
        QCOMPARE(stab.name.persona, QStringLiteral("ROG"));
        QVERIFY(stab.realEstate);

        const CharacterFiles &house = picked.at(QStringLiteral("deflub_bristle"));
        QVERIFY(!house.inventory);
        QVERIFY(house.realEstate);
        QCOMPARE(house.name.character, QStringLiteral("Deflub"));
    }

    void sampleFolderPicksOnePerCharacter()
    {
        if (!hasSamples())
            QSKIP("Sample dumps in Design INFO are not present");

        const auto picked = pickNewestFiles(scanFolder(sampleDir()));
        std::set<QString> keys;
        for (const auto &[key, files] : picked)
            keys.insert(key);

        QVERIFY(keys.count(QStringLiteral("neclub_xegony")));
        QVERIFY(keys.count(QStringLiteral("stablub_bristle")));
        QVERIFY(keys.count(QStringLiteral("deflub_bristle")));
        QVERIFY(!picked.at(QStringLiteral("deflub_bristle")).inventory);
        QVERIFY(picked.at(QStringLiteral("neclub_xegony")).inventory);
    }

    void windows1252Fallback()
    {
        const QByteArray bytes("Location\tName\tID\tCount\tSlots\nCharm\tCaf\xE9 Charm \x96 Rare\t42\t1\t6\n");
        const ParseResult r = parseInventoryText(decodeDumpText(bytes));
        QCOMPARE(r.items.size(), std::size_t(1));
        QCOMPARE(r.items[0].name, QStringLiteral("Café Charm – Rare"));

        const QByteArray utf8 = QStringLiteral("Café").toUtf8();
        QCOMPARE(decodeDumpText(utf8), QStringLiteral("Café"));
    }

    void versionComparison()
    {
        QVERIFY(isNewerVersion(QStringLiteral("3.0.1"), QStringLiteral("3.0.0")));
        QVERIFY(isNewerVersion(QStringLiteral("v3.1.0"), QStringLiteral("3.0.9")));
        QVERIFY(isNewerVersion(QStringLiteral("10.0.0"), QStringLiteral("9.9.9")));   // numbers, not text
        QVERIFY(isNewerVersion(QStringLiteral("3.0.0.1"), QStringLiteral("3.0.0")));
        QVERIFY(!isNewerVersion(QStringLiteral("3.0.0"), QStringLiteral("3.0.0")));
        QVERIFY(!isNewerVersion(QStringLiteral("3.0"), QStringLiteral("3.0.0")));
        QVERIFY(!isNewerVersion(QStringLiteral("2.9.9"), QStringLiteral("3.0.0")));
        QVERIFY(!isNewerVersion(QStringLiteral("garbage"), QStringLiteral("3.0.0")));
        QVERIFY(!isNewerVersion(QStringLiteral("4.0.0-beta"), QStringLiteral("3.0.0")));
        QVERIFY(!isNewerVersion(QStringLiteral("4.0.0"), QStringLiteral("")));
    }

    void releaseParsing()
    {
        const QByteArray good = json(
            "{'tag_name': 'v3.1.0', 'draft': false, 'prerelease': false,"
            " 'html_url': 'https://github.com/Neclub/eq-offline-inventory-search/releases/tag/v3.1.0',"
            " 'assets': ["
            "  {'name': 'notes.txt', 'size': 5,"
            "   'browser_download_url': 'https://github.com/Neclub/eq-offline-inventory-search/releases/download/v3.1.0/notes.txt'},"
            "  {'name': 'EQOfflineInventory-Setup-3.1.0.msi', 'size': 1234,"
            "   'digest': 'sha256:ABCDEF0123',"
            "   'browser_download_url': 'https://github.com/Neclub/eq-offline-inventory-search/releases/download/v3.1.0/EQOfflineInventory-Setup-3.1.0.msi'}"
            "]}");
        const auto info = parseLatestRelease(good);
        QVERIFY(info);
        QCOMPARE(info->version, QStringLiteral("3.1.0"));
        QCOMPARE(info->size, qint64(1234));
        QCOMPARE(info->sha256, QStringLiteral("abcdef0123"));
        QVERIFY(info->installerUrl.toString().endsWith(QStringLiteral("EQOfflineInventory-Setup-3.1.0.msi")));
        QVERIFY(info->pageUrl.isValid());

        // No digest from GitHub: still usable, just unchecked.
        QByteArray noDigest = good;
        noDigest.replace("\"digest\": \"sha256:ABCDEF0123\",", "");
        QVERIFY(noDigest.size() < good.size());
        const auto unchecked = parseLatestRelease(noDigest);
        QVERIFY(unchecked);
        QVERIFY(unchecked->sha256.isEmpty());

        // Drafts, pre-releases, junk, and releases without an installer are ignored.
        QByteArray draft = good;
        draft.replace("\"draft\": false", "\"draft\": true");
        QVERIFY(!parseLatestRelease(draft));
        QByteArray pre = good;
        pre.replace("\"prerelease\": false", "\"prerelease\": true");
        QVERIFY(!parseLatestRelease(pre));
        QVERIFY(!parseLatestRelease("not json"));
        QVERIFY(!parseLatestRelease(json("{'tag_name': 'v3.1.0', 'assets': []}")));
        QVERIFY(!parseLatestRelease(json("{'tag_name': 'nightly', 'assets': []}")));
    }

    void onlyOwnReleasesAreTrusted()
    {
        const QString base = QStringLiteral("https://github.com/Neclub/eq-offline-inventory-search/releases/download/");
        QVERIFY(isTrustedInstallerUrl(QUrl(base + QStringLiteral("v3.1.0/Setup.msi"))));
        QVERIFY(!isTrustedInstallerUrl(QUrl(QStringLiteral("http://github.com/Neclub/eq-offline-inventory-search/releases/download/v3.1.0/Setup.msi"))));
        QVERIFY(!isTrustedInstallerUrl(QUrl(QStringLiteral("https://evil.example/Neclub/eq-offline-inventory-search/releases/download/v3.1.0/Setup.msi"))));
        QVERIFY(!isTrustedInstallerUrl(QUrl(QStringLiteral("https://github.com/Someone/else/releases/download/v1/Setup.msi"))));
        QVERIFY(!isTrustedInstallerUrl(QUrl()));

        // An MSI hosted somewhere untrusted is skipped even if the rest of the release looks fine.
        const QByteArray bad = json(
            "{'tag_name': 'v9.0.0', 'assets': ["
            "{'name': 'Setup.msi', 'size': 1, 'browser_download_url': 'https://evil.example/Setup.msi'}]}");
        QVERIFY(!parseLatestRelease(bad));
    }
};

QTEST_GUILESS_MAIN(ParserTests)
#include "parser_tests.moc"
