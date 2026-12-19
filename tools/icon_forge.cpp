// Builds the PNG sizes and the multi-size .ico the app ships with.
// The source is either an .svg (drawn art) or a photo (.jpg/.png) shot on a flat pure-green
// background: the green is keyed out and the subject is centered on a transparent square.
// Usage: icon_forge <icon.svg|icon-source.jpg> <output-dir>

#include <QBuffer>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QPainter>
#include <QSvgRenderer>
#include <QtEndian>

#include <algorithm>
#include <cstdio>
#include <vector>

namespace {

// Removes a flat green background. "Greenness" is how far green is above the larger of red
// and blue; leather, brass, wood and glass are never green-dominant. Edge pixels get a soft
// alpha and their green spill is clamped so no green fringe remains.
QImage keyOutGreen(const QImage &source)
{
    QImage image = source.convertToFormat(QImage::Format_ARGB32);
    constexpr int kSolid = 30;  // greenness at or below this stays fully opaque
    constexpr int kClear = 110; // greenness at or above this is fully transparent
    for (int y = 0; y < image.height(); ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(image.scanLine(y));
        for (int x = 0; x < image.width(); ++x) {
            const int r = qRed(line[x]);
            const int g = qGreen(line[x]);
            const int b = qBlue(line[x]);
            const int other = std::max(r, b);
            const int greenness = g - other;
            int alpha = 255;
            if (greenness >= kClear)
                alpha = 0;
            else if (greenness > kSolid)
                alpha = 255 * (kClear - greenness) / (kClear - kSolid);
            line[x] = qRgba(r, std::min(g, other), b, alpha);
        }
    }
    return image;
}

// Crops to the visible subject and centers it on a transparent square with a small margin.
QImage centerOnSquare(const QImage &keyed)
{
    int left = keyed.width(), top = keyed.height(), right = -1, bottom = -1;
    for (int y = 0; y < keyed.height(); ++y) {
        const QRgb *line = reinterpret_cast<const QRgb *>(keyed.constScanLine(y));
        for (int x = 0; x < keyed.width(); ++x) {
            if (qAlpha(line[x]) > 24) {
                left = std::min(left, x);
                right = std::max(right, x);
                top = std::min(top, y);
                bottom = std::max(bottom, y);
            }
        }
    }
    if (right < left || bottom < top)
        return keyed;
    const QImage subject = keyed.copy(left, top, right - left + 1, bottom - top + 1);
    const int side = static_cast<int>(std::max(subject.width(), subject.height()) * 1.06);
    QImage square(side, side, QImage::Format_ARGB32);
    square.fill(Qt::transparent);
    QPainter painter(&square);
    painter.drawImage((side - subject.width()) / 2, (side - subject.height()) / 2, subject);
    return square;
}

QByteArray toPng(const QImage &image)
{
    QByteArray png;
    QBuffer buffer(&png);
    buffer.open(QIODevice::WriteOnly);
    image.save(&buffer, "PNG");
    return png;
}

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
    return toPng(image);
}

QByteArray renderPng(const QImage &square, int size)
{
    // Premultiplied alpha keeps the soft edge free of dark halos while scaling.
    const QImage premultiplied = square.convertToFormat(QImage::Format_ARGB32_Premultiplied);
    return toPng(premultiplied.scaled(size, size, Qt::IgnoreAspectRatio, Qt::SmoothTransformation));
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
        std::fprintf(stderr, "Usage: icon_forge <icon.svg|icon-source.jpg> <output-dir>\n");
        return 2;
    }

    const QString inPath = QString::fromLocal8Bit(argv[1]);
    const QString outDir = QString::fromLocal8Bit(argv[2]);
    const bool isSvg = QFileInfo(inPath).suffix().compare(QStringLiteral("svg"), Qt::CaseInsensitive) == 0;

    QSvgRenderer svg;
    QImage photo;
    if (isSvg) {
        svg.load(inPath);
        if (!svg.isValid()) {
            std::fprintf(stderr, "Could not read %s\n", argv[1]);
            return 1;
        }
    } else {
        const QImage loaded(inPath);
        if (loaded.isNull()) {
            std::fprintf(stderr, "Could not read %s\n", argv[1]);
            return 1;
        }
        photo = centerOnSquare(keyOutGreen(loaded));
        if (!writeFile(outDir + QStringLiteral("/icon-cutout.png"), toPng(photo)))
            return 1;
    }
    const auto render = [&](int size) { return isSvg ? renderPng(svg, size) : renderPng(photo, size); };

    std::vector<std::pair<int, QByteArray>> icoImages;
    for (const int size : {16, 24, 32, 48, 64, 128, 256}) {
        QByteArray png = render(size);
        icoImages.emplace_back(size, png);
        if (size == 48 || size == 256) {
            if (!writeFile(QStringLiteral("%1/icon-%2.png").arg(outDir).arg(size), png))
                return 1;
        }
    }
    if (!writeFile(outDir + QStringLiteral("/icon-512.png"), render(512)))
        return 1;
    if (!writeFile(outDir + QStringLiteral("/app.ico"), buildIco(icoImages)))
        return 1;

    std::printf("Wrote icons to %s\n", qPrintable(outDir));
    return 0;
}
