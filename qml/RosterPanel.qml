import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Shapes
import EQInventory.Backend

// LOADED CHARACTERS: character chips (or a dashed empty well) plus the load buttons.
// The header collapses the section to a one-line summary; the choice is remembered.
ColumnLayout {
    id: panel

    signal addFilesRequested()
    signal addFolderRequested()

    spacing: 10

    readonly property bool hasCharacters: Store.roster.count > 0
    readonly property bool collapsed: hasCharacters && Store.rosterCollapsed

    function toggleCollapsed() {
        if (hasCharacters)
            Store.rosterCollapsed = !Store.rosterCollapsed
    }

    RowLayout {
        spacing: 8
        Layout.fillWidth: true

        // The whole title is the expand / collapse toggle.
        AbstractButton {
            id: toggle
            enabled: panel.hasCharacters
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            Layout.fillWidth: true
            implicitHeight: 24
            onClicked: panel.toggleCollapsed()
            Accessible.name: (panel.collapsed ? "Expand" : "Collapse") + " loaded characters"

            contentItem: RowLayout {
                spacing: 8
                IconGlyph {
                    visible: panel.hasCharacters
                    name: "chevronDown"
                    size: 16
                    strokeWidth: 2.4
                    color: toggle.hovered ? Theme.text : Theme.kicker
                    rotation: panel.collapsed ? -90 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }
                }
                Kicker {
                    text: "Loaded characters"
                }
                Rectangle {
                    visible: panel.hasCharacters
                    implicitWidth: countText.implicitWidth + 14
                    implicitHeight: 22
                    radius: 11
                    color: Theme.raised
                    border.width: 1
                    border.color: Theme.hairline
                    Text {
                        id: countText
                        anchors.centerIn: parent
                        text: Store.roster.count
                        color: Theme.text
                        font.pixelSize: Theme.fontSmall
                        font.weight: Theme.weightStrong
                    }
                }
                Item { Layout.fillWidth: true }
            }
            background: Rectangle {
                anchors.fill: parent
                anchors.leftMargin: -6
                anchors.rightMargin: -2
                anchors.topMargin: -3
                anchors.bottomMargin: -3
                radius: 6
                color: toggle.hovered ? Theme.raisedHover : "transparent"
                border.width: toggle.visualFocus ? Theme.focusWidth : 0
                border.color: Theme.focus
            }
            ToolTip.visible: hovered
            ToolTip.delay: 600
            ToolTip.text: panel.collapsed ? "Show the character list" : "Hide the character list"
        }
        AppButton {
            text: "Clear"
            iconName: "trash"
            variant: "text"
            Accessible.name: "Clear all characters"
            visible: panel.hasCharacters && !panel.collapsed
            Layout.topMargin: -6
            Layout.bottomMargin: -6
            onClicked: Store.clearAll()
        }
    }

    // One-line summary while collapsed; clicking it expands the list again.
    AbstractButton {
        id: summary
        visible: panel.collapsed
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        Layout.fillWidth: true
        implicitHeight: 32
        onClicked: panel.toggleCollapsed()

        readonly property int shown: Store.shownCharacterCount
        readonly property int total: Store.roster.count

        contentItem: RowLayout {
            spacing: 8
            IconGlyph {
                name: summary.shown === summary.total ? "users" : "filter"
                size: 16
                color: summary.shown === summary.total ? Theme.textSecondary : Theme.warning
                Layout.leftMargin: 10
            }
            Text {
                text: summary.shown === summary.total
                      ? "All " + summary.total + " characters shown"
                      : summary.shown + " of " + summary.total + " characters shown"
                color: summary.hovered ? Theme.text : Theme.textSecondary
                font.pixelSize: Theme.fontBody
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }
        background: Rectangle {
            radius: height / 2
            color: summary.hovered ? Theme.raisedHover : Theme.raised
            border.width: 1
            border.color: Theme.hairline
        }
    }

    // Empty well
    Item {
        visible: Store.roster.count === 0
        Layout.fillWidth: true
        implicitHeight: 108

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.hairline
                strokeWidth: 1.5
                strokeStyle: ShapePath.DashLine
                dashPattern: [4, 3]
                fillColor: Theme.tint(Theme.raised, 0.5)
                PathRectangle {
                    x: 1; y: 1
                    width: panel.width - 2
                    height: 106
                    radius: Theme.radiusControl + 2
                }
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 10
            IconGlyph {
                name: "folder"
                size: 34
                strokeWidth: 1.8
                color: Theme.halo
                Layout.alignment: Qt.AlignHCenter
            }
            Text {
                text: "No inventory files loaded"
                color: Theme.textSecondary
                font.pixelSize: Theme.fontBody
                Layout.alignment: Qt.AlignHCenter
            }
        }
    }

    // Every character is visible as a chip (unless collapsed), in equal-width columns so names line up.
    GridLayout {
        id: chips
        visible: panel.hasCharacters && !panel.collapsed
        Layout.fillWidth: true
        columns: 3
        uniformCellWidths: true
        columnSpacing: 6
        rowSpacing: 6

        Repeater {
            model: Store.roster
            delegate: CharacterChip {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
            }
        }
    }

    RowLayout {
        visible: !panel.collapsed
        spacing: 8
        Layout.fillWidth: true
        AppButton {
            text: "Add Files"
            iconName: "filePlus"
            Layout.fillWidth: true
            onClicked: panel.addFilesRequested()
        }
        AppButton {
            text: "Add Folder"
            iconName: "folder"
            Layout.fillWidth: true
            onClicked: panel.addFolderRequested()
        }
    }
}
