import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Themed menu row with an optional leading icon and a submenu arrow.
MenuItem {
    id: item

    property string iconName: ""
    property bool destructive: false

    implicitHeight: 42
    hoverEnabled: true
    arrow: IconGlyph {
        x: item.width - width - 12
        anchors.verticalCenter: parent.verticalCenter
        name: "chevronDown"
        rotation: -90
        size: 15
        color: Theme.textSecondary
        visible: item.subMenu !== null
    }
    indicator: Item {}
    contentItem: RowLayout {
        spacing: 12
        IconGlyph {
            name: item.iconName
            size: 17
            color: item.destructive ? Theme.danger : (item.highlighted ? Theme.text : Theme.textSecondary)
            Layout.leftMargin: 4
        }
        Text {
            text: item.text
            color: item.destructive ? Theme.danger : Theme.text
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }
    background: Rectangle {
        radius: 6
        color: item.highlighted ? Theme.rowHover : "transparent"
    }
}
