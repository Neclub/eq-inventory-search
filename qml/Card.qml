import QtQuick

// A raised panel with a hairline border and a lighter top edge so it lifts off the canvas.
Rectangle {
    id: card

    default property alias content: inner.data
    property int padding: Theme.pagePadding
    property color fill: Theme.card

    radius: Theme.radiusCard
    color: fill
    border.width: 1
    border.color: Theme.hairline

    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            topMargin: 1
            leftMargin: card.radius
            rightMargin: card.radius
        }
        height: 1
        color: Theme.cardEdge
        visible: !Theme.light && !Theme.highContrast
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: card.padding
    }
}
