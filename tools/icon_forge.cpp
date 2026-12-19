// Renders assets/icon.svg into the PNG sizes and the multi-size .ico the app ships with.
// Usage: icon_forge <icon.svg> <output-dir>

#include <QBuffer>
#include <QFile>
#include <QGuiApplication>
#include <QImage>
#include <QPainter>
#include <QSvgRenderer>
#include <QtEndian>

#include <cstdio>
#include <vector>

namespace {

QByteArray renderPng(QSvgRenderer &svg, int size)
{
    QImage image(size, size, QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::transparent);
    {
        QPainter painter(&image);
        painter.setRenderHint(QPainter::Antialiasing);
        painter.setRenderHint(QPainter::SmoothPixmapTransform);
        svg.render(&painter, QRectF(0, 0, size, size));
    }
    QByteArray png;
    QBuffer buffer(&png);
    buffer.open(QIODevice::WriteOnly);
    image.save(&buffer, "PNG");
    return png;
}

void put16(QByteArray &out, quint16 v)
{
    v = qToLittleEndian(v);
    out.append(reinterpret_cast<const char *>(&v), 2);
}

void put32(QByteArray &out, quint32 v)
{
    v = qToLittleEndian(v);
    out.append(reinterpret_cast<const char *>(&v), 4);
}

// ICO files may hold PNG images directly; Windows Vista and later read them.
QByteArray buildIco(const std::vector<std::pair<int, QByteArray>> &images)
{
    QByteArray out;
    put16(out, 0);
    put16(out, 1);
    put16(out, static_cast<quint16>(images.size()));

    quint32 offset = 6 + 16 * static_cast<quint32>(images.size());
    for (const auto &[size, png] : images) {
        out.append(static_cast<char>(size >= 256 ? 0 : size));
        out.append(static_cast<char>(size >= 256 ? 0 : size));
        out.append('\0');
        out.append('\0');
        put16(out, 1);
        put16(out, 32);
        put32(out, static_cast<quint32>(png.size()));
        put32(out, offset);
        offset += static_cast<quint32>(png.size());
    }
    for (const auto &[size, png] : images)
        out.append(png);
    return out;
}

bool writeFile(const QString &path, const QByteArray &data)
{
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly) || file.write(data) != data.size()) {
        std::fprintf(stderr, "Could not write %s\n", qPrintable(path));
        return false;
    }
    return true;
}

} // namespace

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    if (argc != 3) {
        std::fprintf(stderr, "Usage: icon_forge <icon.svg> <output-dir>\n");
        return 2;
    }

    QSvgRenderer svg(QString::fromLocal8Bit(argv[1]));
    if (!svg.isValid()) {
        std::fprintf(stderr, "Could not read %s\n", argv[1]);
        return 1;
    }
    const QString outDir = QString::fromLocal8Bit(argv[2]);

    std::vector<std::pair<int, QByteArray>> icoImages;
    for (const int size : {16, 24, 32, 48, 64, 128, 256}) {
        QByteArray png = renderPng(svg, size);
        icoImages.emplace_back(size, png);
        if (size == 48 || size == 256) {
            if (!writeFile(QStringLiteral("%1/icon-%2.png").arg(outDir).arg(size), png))
                return 1;
        }
    }
    if (!writeFile(outDir + QStringLiteral("/icon-512.png"), renderPng(svg, 512)))
        return 1;
    if (!writeFile(outDir + QStringLiteral("/app.ico"), buildIco(icoImages)))
        return 1;

    std::printf("Wrote icons to %s\n", qPrintable(outDir));
    return 0;
}
