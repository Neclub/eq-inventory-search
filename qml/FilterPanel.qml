import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// FILTERS: item name and ID, server and slot, location chips, Reset / Find Items.
ColumnLayout {
    id: panel

    spacing: 8

    function focusSearch() {
        nameField.forceActiveFocus()
        nameField.selectAll()
    }

    component FieldLabel: Text {
        color: Theme.text
        font.pixelSize: Theme.fontBody
        font.weight: Theme.weightStrong
        Layout.topMargin: 4
    }

    Kicker { text: "Filters" }

    GridLayout {
        columns: 2
        columnSpacing: 10
        rowSpacing: 8
        Layout.fillWidth: true

        FieldLabel { text: "Item name" }
        FieldLabel { text: "Item ID" }
        AppTextField {
            id: nameField
            Layout.fillWidth: true
            Layout.preferredWidth: 17
            placeholderText: "Search…"
            text: Store.nameFilter
            onTextEdited: Store.nameFilter = text
            onTextChanged: if (text === "" && Store.nameFilter !== "") Store.nameFilter = ""
            onAccepted: Store.findItems()
            Accessible.name: "Item name"
        }
        AppTextField {
            id: idField
            iconName: ""
            Layout.fillWidth: true
            Layout.preferredWidth: 10
            placeholderText: "Exact ID"
            validator: RegularExpressionValidator { regularExpression: /[0-9]{0,10}/ }
            inputMethodHints: Qt.ImhDigitsOnly
            text: Store.idFilter
            onTextEdited: Store.idFilter = text
            onTextChanged: if (text === "" && Store.idFilter !== "") Store.idFilter = ""
            onAccepted: Store.findItems()
            Accessible.name: "Item ID"
        }
    }

    GridLayout {
        columns: 2
        uniformCellWidths: true
        columnSpacing: 10
        rowSpacing: 8
        Layout.fillWidth: true

        FieldLabel { text: "Server" }
        FieldLabel { text: "Slot" }
        AppComboBox {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            model: ["All"].concat(Store.servers)
            currentIndex: Math.max(0, Store.servers.indexOf(Store.serverFilter) + 1)
            onActivated: index => Store.serverFilter = index === 0 ? "" : Store.servers[index - 1]
            Accessible.name: "Server"
        }
        AppComboBox {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            model: ["All"].concat(Store.slotOptions)
            currentIndex: Math.max(0, Store.slotOptions.indexOf(Store.slotFilter) + 1)
            onActivated: index => Store.slotFilter = index === 0 ? "" : Store.slotOptions[index - 1]
            Accessible.name: "Slot"
        }
    }

    FieldLabel { text: "Location" }
    GridLayout {
        Layout.fillWidth: true
        columns: 2
        uniformCellWidths: true
        columnSpacing: 6
        rowSpacing: 6

        Repeater {
            model: [
                { label: "Equipped", flag: 1 },
                { label: "Bags", flag: 2 },
                { label: "Bank", flag: 4 },
                { label: "Shared Bank", flag: 8 },
                { label: "Key Ring", flag: 16 },
                { label: "Real Estate", flag: 32 },
                { label: "Gear list", flag: 64 }
            ]
            delegate: Chip {
                required property var modelData
                text: modelData.label
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.columnSpan: modelData.flag === 64 ? 2 : 1
                checked: (Store.groupMask & modelData.flag) !== 0
                onClicked: Store.toggleGroup(modelData.flag)
                ToolTip.visible: hovered && modelData.flag === 64
                ToolTip.delay: 500
                ToolTip.text: "The gear summary at the end of each dump. Off by default because it repeats equipped items."
            }
        }
    }

    RowLayout {
        spacing: 8
        Layout.fillWidth: true
        Layout.topMargin: 10
        AppButton {
            text: "Reset"
            iconName: "reset"
            variant: "quiet"
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            onClicked: Store.resetFilters()
        }
        AppButton {
            text: "Find Items"
            iconName: "search"
            variant: "primary"
            Layout.fillWidth: true
            Layout.preferredWidth: 1.4
            onClicked: Store.findItems()
        }
    }
}
