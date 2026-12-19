import QtQuick

// The roster checkbox visual. The row handles clicks and keyboard.
Rectangle {
    id: box

    property bool checked: false
    property bool hovered: false

    implicitWidth: 22
    implicitHeight: 22
    radius: 6
    color: checked ? Theme.primary : (hovered ? Theme.raisedHover : "transparent")
    border.width: checked ? 0 : 2
    border.color: hovered ? Theme.text : Theme.textSecondary

    Behavior on color { ColorAnimation { duration: Theme.durFast } }

    IconGlyph {
        anchors.centerIn: parent
        name: "check"
        size: 16
        strokeWidth: 3
        color: Theme.onPrimary
        opacity: box.checked ? 1 : 0
        scale: box.checked ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
        Behavior on scale { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutBack } }
    }
}
