import QtQuick

// Small uppercase section heading (LOADED CHARACTERS, FILTERS, RESULTS).
Text {
    color: Theme.kicker
    font.pixelSize: Theme.fontSmall
    font.weight: Font.Bold
    font.letterSpacing: 1.6
    font.capitalization: Font.AllUppercase
    elide: Text.ElideRight
}
