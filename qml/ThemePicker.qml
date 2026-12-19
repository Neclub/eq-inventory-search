import QtQuick
import QtQuick.Controls.Basic
import EQInventory.Backend

// Theme dropdown in the header. Each option shows a swatch; the choice is saved by Store.
AppComboBox {
    id: picker

    model: Theme.themes
    textRole: "name"
    currentIndex: Theme.themes.findIndex(t => t.name === Store.theme)
    onActivated: index => Store.theme = Theme.themes[index].name
    leftPadding: 10
    implicitWidth: 210
    maxPopupHeight: 10 * 42 + 12
    Accessible.name: "Theme"

    ToolTip.visible: hovered && !popup.visible
    ToolTip.delay: 600
    ToolTip.text: "Color theme"

    contentItem: Row {
        spacing: 10
        ThemeSwatch {
            anchors.verticalCenter: parent.verticalCenter
            theme: picker.currentIndex >= 0 ? Theme.themes[picker.currentIndex] : Theme.current
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: picker.availableWidth - 44
            text: picker.displayText
            color: Theme.text
            font: picker.font
            elide: Text.ElideRight
        }
    }

    delegate: ItemDelegate {
        id: option
        required property int index
        required property var modelData

        width: ListView.view ? ListView.view.width : picker.width
        height: 42
        hoverEnabled: true
        highlighted: picker.highlightedIndex === index

        contentItem: Row {
            spacing: 12
            ThemeSwatch {
                anchors.verticalCenter: parent.verticalCenter
                theme: option.modelData
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: option.width - 34 - 12 - 40
                text: option.modelData.name
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: picker.currentIndex === option.index ? Theme.weightStrong : Theme.weightNormal
                elide: Text.ElideRight
            }
            IconGlyph {
                anchors.verticalCenter: parent.verticalCenter
                name: "check"
                size: 16
                strokeWidth: 2.6
                color: Theme.highContrast ? Theme.link : Theme.primaryHover
                opacity: picker.currentIndex === option.index ? 1 : 0
            }
        }
        background: Rectangle {
            radius: 6
            color: option.highlighted || option.hovered ? Theme.rowHover : "transparent"
        }
    }
}
