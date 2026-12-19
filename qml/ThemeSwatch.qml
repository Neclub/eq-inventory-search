import QtQuick

// Small preview of a theme: its background with a text dot and an accent dot.
Rectangle {
    id: swatch

    required property var theme

    implicitWidth: 34
    implicitHeight: 22
    radius: 6
    color: theme.canvasBottom
    border.width: 1
    border.color: Theme.hairline

    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        width: 8
        height: 8
        radius: 4
        color: swatch.theme.text
    }
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: swatch.theme.primary
    }
}
