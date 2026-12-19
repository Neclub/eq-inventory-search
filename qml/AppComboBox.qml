import QtQuick
import QtQuick.Controls.Basic

// Custom dropdown: themed field, chevron, and a themed popup list.
ComboBox {
    id: combo

    property string placeholder: ""
    property int maxPopupHeight: 360

    implicitHeight: Theme.controlHeight + 2
    hoverEnabled: true
    font.pixelSize: Theme.fontBody
    leftPadding: 14
    rightPadding: 40
    displayText: currentIndex < 0 && placeholder !== "" ? placeholder : currentText

    contentItem: Text {
        text: combo.displayText
        color: combo.currentIndex < 0 ? Theme.placeholder : Theme.text
        font: combo.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: IconGlyph {
        x: combo.width - width - 14
        anchors.verticalCenter: parent.verticalCenter
        name: "chevronDown"
        size: 17
        color: combo.hovered || combo.popup.visible ? Theme.text : Theme.textSecondary
        rotation: combo.popup.visible ? 180 : 0
        Behavior on rotation { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }
    }

    background: Rectangle {
        radius: Theme.radiusControl
        color: combo.hovered && !combo.popup.visible ? Theme.raisedHover : Theme.raised
        border.width: combo.visualFocus || combo.popup.visible ? Theme.focusWidth : 1
        border.color: combo.visualFocus || combo.popup.visible ? Theme.focus
                    : (combo.hovered ? Theme.textSecondary : Theme.hairline)
        Behavior on color { ColorAnimation { duration: Theme.durFast } }
    }

    delegate: ItemDelegate {
        id: option
        required property int index
        required property var modelData

        width: ListView.view ? ListView.view.width : combo.width
        height: 40
        hoverEnabled: true
        highlighted: combo.highlightedIndex === index

        contentItem: Row {
            spacing: 10
            IconGlyph {
                anchors.verticalCenter: parent.verticalCenter
                name: "check"
                size: 15
                strokeWidth: 2.6
                color: Theme.highContrast ? Theme.link : Theme.primaryHover
                opacity: combo.currentIndex === option.index ? 1 : 0
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: option.modelData
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: combo.currentIndex === option.index ? Theme.weightStrong : Theme.weightNormal
                elide: Text.ElideRight
                width: option.width - 60
            }
        }
        background: Rectangle {
            radius: 6
            color: option.highlighted || option.hovered ? Theme.rowHover : "transparent"
        }
    }

    popup: Popup {
        y: combo.height + 6
        width: Math.max(combo.width, 220)
        implicitHeight: Math.min(contentItem.implicitHeight + 12, combo.maxPopupHeight)
        padding: 6

        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durFast }
            NumberAnimation { property: "scale"; from: 0.98; to: 1; duration: Theme.durFast; easing.type: Easing.OutCubic }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durFast }
        }

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: combo.popup.visible ? combo.delegateModel : null
            currentIndex: combo.highlightedIndex
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
        }

        background: Rectangle {
            radius: Theme.radiusControl + 2
            color: Theme.card
            border.width: 1
            border.color: Theme.hairline
        }
    }
}
