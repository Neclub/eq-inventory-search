import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// Sticky sortable header plus a virtualized TableView of results.
Item {
    id: root

    property int selectedRow: -1
    property int hoveredRow: -1
    readonly property var headers: ["Character", "Item Name", "Qty", "Location", "Item ID"]
    // Space inside each cell, left and right.
    readonly property int cellPadding: 14
    // Only Item ID is right-aligned. Qty is left-aligned like the other columns so it
    // keeps an even gap from Location.
    function isRightAligned(column) { return column === 4 }
    readonly property real usableWidth: width - (vbar.visible ? vbar.width : 0)

    // Character, Qty, and Item ID hold short values, so they get compact widths
    // (with limits). Item Name and Location share all the space that is left.
    readonly property real characterWidth: Math.max(120, Math.min(usableWidth * 0.14, 160))
    readonly property real qtyWidth: 84
    readonly property real idWidth: Math.max(88, Math.min(usableWidth * 0.10, 120))
    readonly property real flexWidth: Math.max(0, usableWidth - characterWidth - qtyWidth - idWidth)

    function columnWidth(c) {
        switch (c) {
        case 0: return Math.floor(characterWidth)
        case 1: return Math.floor(flexWidth * 0.5)
        case 2: return qtyWidth
        case 3: return Math.floor(flexWidth * 0.5)
        default: return Math.floor(idWidth)
        }
    }
    function inspectSelected() {
        if (selectedRow >= 0)
            Store.openItemAt(selectedRow)
    }
    function moveSelection(delta) {
        const count = table.rows
        if (count === 0)
            return
        selectedRow = Math.max(0, Math.min(count - 1, (selectedRow < 0 ? 0 : selectedRow + delta)))
        table.positionViewAtRow(selectedRow, TableView.Contain)
    }

    Connections {
        target: Store.results
        function onModelReset() {
            root.selectedRow = -1
            root.hoveredRow = -1
        }
    }

    onUsableWidthChanged: table.forceLayout()

    // Brief confirmation after an item name is copied.
    Connections {
        target: Store
        function onCopiedToClipboard(text) {
            toastText.text = "Copied  " + text
            toast.show()
        }
    }

    // Header
    Rectangle {
        id: headerBar
        anchors.left: parent.left
        anchors.right: parent.right
        height: 42
        color: Theme.raised
        radius: Theme.radiusControl

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Theme.radiusControl
            color: Theme.raised
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.hairline
        }

        Row {
            anchors.fill: parent
            Repeater {
                model: 5
                delegate: AbstractButton {
                    id: head
                    required property int index
                    readonly property bool sorted: Store.sortColumn === index
                    readonly property bool rightAligned: root.isRightAligned(index)

                    width: root.columnWidth(index)
                    height: headerBar.height
                    hoverEnabled: true
                    focusPolicy: Qt.TabFocus
                    onClicked: Store.sortBy(index)
                    Accessible.name: "Sort by " + root.headers[index]

                    // Item Name header: tell the user names can be clicked to copy.
                    ToolTip.visible: index === 1 && hovered
                    ToolTip.delay: 600
                    ToolTip.text: "Click an item name in the list to copy it to your clipboard"

                    contentItem: Item {
                        RowLayout {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: head.rightAligned ? undefined : parent.left
                            anchors.right: head.rightAligned ? parent.right : undefined
                            anchors.leftMargin: root.cellPadding
                            anchors.rightMargin: root.cellPadding
                            spacing: 4
                            layoutDirection: head.rightAligned ? Qt.RightToLeft : Qt.LeftToRight
                            Text {
                                text: root.headers[head.index]
                                color: head.sorted || head.hovered ? Theme.text : Theme.textSecondary
                                font.pixelSize: Theme.fontSmall
                                font.weight: Font.Bold
                                font.letterSpacing: 1.2
                                font.capitalization: Font.AllUppercase
                            }
                            IconGlyph {
                                name: Store.sortAscending ? "chevronUp" : "chevronDown"
                                size: 14
                                strokeWidth: 2.6
                                color: Theme.highContrast ? Theme.link : Theme.primaryHover
                                opacity: head.sorted ? 1 : 0
                            }
                        }
                    }
                    background: Rectangle {
                        color: head.hovered ? Theme.raisedHover : "transparent"
                        radius: Theme.radiusControl
                        border.width: head.visualFocus ? Theme.focusWidth : 0
                        border.color: Theme.focus
                    }
                }
            }
        }
    }

    TableView {
        id: table
        anchors.top: headerBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: 2
        clip: true
        model: Store.results
        boundsBehavior: Flickable.StopAtBounds
        reuseItems: true
        focus: true
        keyNavigationEnabled: false
        pointerNavigationEnabled: false
        columnWidthProvider: column => root.columnWidth(column)
        rowHeightProvider: () => Theme.rowHeight

        Keys.onUpPressed: root.moveSelection(-1)
        Keys.onDownPressed: root.moveSelection(1)
        Keys.onPressed: event => {
            if (event.key === Qt.Key_PageDown) { root.moveSelection(Math.floor(table.height / Theme.rowHeight)); event.accepted = true }
            else if (event.key === Qt.Key_PageUp) { root.moveSelection(-Math.floor(table.height / Theme.rowHeight)); event.accepted = true }
            else if (event.key === Qt.Key_Home) { root.moveSelection(-table.rows); event.accepted = true }
            else if (event.key === Qt.Key_End) { root.moveSelection(table.rows); event.accepted = true }
        }
        Keys.onReturnPressed: root.inspectSelected()
        Keys.onEnterPressed: root.inspectSelected()

        ScrollBar.vertical: ScrollBar {
            id: vbar
            policy: ScrollBar.AsNeeded
            minimumSize: 0.04
            contentItem: Rectangle {
                implicitWidth: vbar.hovered || vbar.pressed ? 10 : 7
                radius: width / 2
                color: vbar.pressed ? Theme.text : (vbar.hovered ? Theme.textSecondary : Theme.tint(Theme.textSecondary, 0.55))
                Behavior on implicitWidth { NumberAnimation { duration: Theme.durFast } }
            }
            background: Item { implicitWidth: 12 }
        }

        delegate: Rectangle {
            id: cell
            required property int row
            required property int column
            required property var display
            required property var itemId

            readonly property bool isLink: column === 4
            readonly property bool isName: column === 1
            readonly property bool alignRight: root.isRightAligned(column)
            readonly property bool selected: root.selectedRow === row
            implicitHeight: Theme.rowHeight

            color: selected ? Theme.rowSelected
                 : root.hoveredRow === row ? Theme.rowHover
                 : (row % 2 === 1 ? Theme.zebra : "transparent")

            Rectangle {
                visible: cell.selected && cell.column === 0
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: parent.height - 12
                radius: 2
                color: Theme.highContrast ? Theme.link : Theme.primary
            }

            Text {
                id: label
                anchors.fill: parent
                anchors.leftMargin: root.cellPadding
                anchors.rightMargin: root.cellPadding
                text: cell.display ?? ""
                color: cell.isLink ? Theme.link
                     : cell.column === 0 ? Theme.textSecondary : Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: cell.column === 1 ? Theme.weightStrong : Theme.weightNormal
                font.underline: (cell.isLink || cell.isName) && linkHover.hovered
                font.features: cell.alignRight ? { "tnum": 1 } : {}
                horizontalAlignment: cell.alignRight ? Text.AlignRight : Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }

            HoverHandler {
                onHoveredChanged: if (hovered) root.hoveredRow = cell.row
                                  else if (root.hoveredRow === cell.row) root.hoveredRow = -1
            }
            HoverHandler {
                id: linkHover
                enabled: cell.isLink || cell.isName
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                onTapped: {
                    root.selectedRow = cell.row
                    table.forceActiveFocus()
                    if (cell.isLink)
                        Store.openItemId(cell.itemId)
                    else if (cell.isName)
                        Store.copyText(String(cell.display))
                }
                onDoubleTapped: if (!cell.isLink) Store.openItemAt(cell.row)
            }

            ToolTip.visible: (cell.isLink || cell.isName) && linkHover.hovered
            ToolTip.delay: 600
            ToolTip.text: cell.isLink ? "Open item " + cell.display + " on EQResource"
                                      : "Click to copy the name for the in-game search"
        }
    }

    Rectangle {
        id: toast
        z: 5
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: Math.min(parent.width - 40, toastRow.implicitWidth + 32)
        height: 40
        radius: 20
        color: Theme.raised
        border.width: 1
        border.color: Theme.success
        opacity: 0
        visible: opacity > 0

        function show() {
            hideTimer.restart()
            opacity = 1
        }

        Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }

        Timer {
            id: hideTimer
            interval: 1800
            onTriggered: toast.opacity = 0
        }

        Row {
            id: toastRow
            anchors.centerIn: parent
            spacing: 8
            IconGlyph {
                name: "check"
                size: 18
                strokeWidth: 2.6
                color: Theme.success
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                id: toastText
                width: Math.min(implicitWidth, root.width - 110)
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Theme.weightStrong
                elide: Text.ElideRight
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
