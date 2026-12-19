import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// RESULTS: header, the results table, and empty states.
Card {
    id: card

    property real shownCount: Store.resultCount
    Behavior on shownCount { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }

    function inspectSelected() { table.inspectSelected() }

    readonly property bool hasFiles: Store.roster.count > 0
    readonly property string countLabel: {
        const n = Math.round(shownCount)
        return n.toLocaleString(Qt.locale(), "f", 0) + (n === 1 ? " result" : " results")
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        // Header: result count and the Inspect button.
        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            Kicker { text: "Results" }
            Text {
                text: card.hasFiles ? card.countLabel : "No results"
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Theme.weightStrong
                font.features: ({ "tnum": 1 })
            }
            Item { Layout.fillWidth: true }
            AppButton {
                text: "Inspect"
                iconName: "external"
                variant: table.selectedRow >= 0 ? "primary" : "secondary"
                enabled: table.selectedRow >= 0
                onClicked: table.inspectSelected()
                ToolTip.visible: hovered
                ToolTip.delay: 600
                ToolTip.text: "Open the selected item on EQResource"
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ResultsTable {
                id: table
                anchors.fill: parent
                visible: card.hasFiles && Store.resultCount > 0
            }

            EmptyState {
                anchors.fill: parent
                visible: !card.hasFiles
                showChest: true
                title: Store.busy ? "Loading inventory files…" : ""
                message: Store.busy ? "" : "Load inventory files and search for items."
            }

            EmptyState {
                anchors.fill: parent
                visible: card.hasFiles && Store.resultCount === 0 && !Store.busy
                iconName: "search"
                title: "No items match these filters"
                message: "Try a shorter name, another server or slot, or turn more locations on."
                actionText: "Reset filters"
                onActionTriggered: Store.resetFilters()
            }
        }
    }
}
