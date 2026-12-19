import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// One loaded character as a toggle chip that fills its grid cell (long names elide).
// Click (or Space) includes or hides their items; right-click (or the Menu key) for
// "Show only", "Show all", and "Remove"; Delete removes. Details are in the tooltip.
AbstractButton {
    id: chip

    required property int index
    required property string name
    required property string server
    required property string persona
    required property bool included
    required property int itemCount
    required property bool hasInventory
    required property bool hasRealEstate

    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitHeight: 32
    implicitWidth: row.implicitWidth + 16
    onClicked: Store.setCharacterEnabled(index, !included)

    Accessible.role: Accessible.CheckBox
    Accessible.checked: included
    Accessible.name: name + " on " + server

    Keys.onDeletePressed: Store.removeCharacter(index)
    Keys.onMenuPressed: openMenu(width / 2, height)

    function openMenu(x, y) {
        menu.popup(chip, x, y)
    }

    scale: down ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }

    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: eventPoint => chip.openMenu(eventPoint.position.x, eventPoint.position.y)
    }

    contentItem: Item {
        RowLayout {
            id: row
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            // Check when included, empty ring when hidden: same width, so chips never jump.
            Item {
                implicitWidth: 15
                implicitHeight: 15
                Layout.alignment: Qt.AlignVCenter
                IconGlyph {
                    anchors.centerIn: parent
                    name: "check"
                    size: 15
                    strokeWidth: 2.6
                    color: Theme.highContrast ? Theme.link : Theme.primaryHover
                    visible: chip.included
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 12
                    height: 12
                    radius: 6
                    color: "transparent"
                    border.width: 1.5
                    border.color: Theme.textSecondary
                    visible: !chip.included
                }
            }
            Text {
                text: chip.name
                color: chip.included || chip.hovered ? Theme.text : Theme.textSecondary
                font.pixelSize: Theme.fontBody
                font.weight: chip.included ? Theme.weightStrong : Theme.weightNormal
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
            }
        }
    }

    background: Item {
        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusControl
            color: chip.included ? Theme.chipOn : (chip.hovered ? Theme.raisedHover : "transparent")
            border.width: chip.included && Theme.highContrast ? 2 : 1
            border.color: chip.included ? (Theme.highContrast ? Theme.link : Theme.primary)
                                        : (chip.hovered ? Theme.textSecondary : Theme.hairline)
            Behavior on color { ColorAnimation { duration: Theme.durMed } }
            Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -(Theme.focusWidth + 2)
            radius: Theme.radiusControl + Theme.focusWidth + 2
            color: "transparent"
            border.width: Theme.focusWidth
            border.color: Theme.focus
            visible: chip.visualFocus
        }
    }

    ToolTip.visible: hovered && !menu.visible
    ToolTip.delay: 450
    ToolTip.text: {
        const parts = [chip.server]
        if (chip.persona !== "")
            parts.push(chip.persona)
        parts.push(chip.hasInventory ? (chip.hasRealEstate ? "inventory + house" : "inventory")
                                     : "house only")
        parts.push(Number(chip.itemCount).toLocaleString(Qt.locale(), "f", 0) + " items")
        return chip.name + "  ·  " + parts.join("  ·  ")
             + "\nClick to " + (chip.included ? "hide" : "show") + " · right-click for more"
    }

    Menu {
        id: menu
        padding: 6
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durFast }
        }
        background: Rectangle {
            implicitWidth: 250
            radius: Theme.radiusControl + 2
            color: Theme.card
            border.width: 1
            border.color: Theme.hairline
        }

        AppMenuItem {
            text: "Show only " + chip.name
            iconName: "filter"
            onTriggered: Store.showOnlyCharacter(chip.index)
        }
        AppMenuItem {
            text: "Show all characters"
            iconName: "users"
            onTriggered: Store.showAllCharacters()
        }
        MenuSeparator {
            contentItem: Rectangle {
                implicitHeight: 1
                color: Theme.hairline
            }
        }
        AppMenuItem {
            text: "Remove " + chip.name
            iconName: "trash"
            destructive: true
            onTriggered: Store.removeCharacter(chip.index)
        }
    }
}
