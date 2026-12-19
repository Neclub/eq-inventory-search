import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// Centered card on a dim scrim. Used for How to use and About.
Popup {
    id: dialog

    property string title: ""
    // Dialogs with their own action buttons hide the built-in Close and name the button to focus.
    property bool showClose: true
    property Item initialFocusItem: null
    default property alias body: bodyColumn.data

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(560, (parent ? parent.width : 560) - 80)
    modal: true
    dim: true
    focus: true
    padding: 0
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    Overlay.modal: Rectangle {
        color: Theme.scrim
        Behavior on opacity { NumberAnimation { duration: Theme.durMed } }
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durMed; easing.type: Easing.OutCubic }
        NumberAnimation { property: "scale"; from: 0.98; to: 1; duration: Theme.durMed; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durFast }
        NumberAnimation { property: "scale"; from: 1; to: 0.98; duration: Theme.durFast }
    }

    background: Rectangle {
        radius: Theme.radiusCard + 2
        color: Theme.card
        border.width: Theme.highContrast ? 2 : 1
        border.color: Theme.hairline
    }

    contentItem: ColumnLayout {
        spacing: 0

        Text {
            text: dialog.title
            color: Theme.highContrast ? Theme.link : Theme.primaryHover
            font.pixelSize: Theme.fontHeading
            font.weight: Theme.weightStrong
            Layout.fillWidth: true
            Layout.margins: 22
            Layout.bottomMargin: 16
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.hairline
        }
        // The body scrolls when the window is too short to show all of it.
        Flickable {
            id: bodyFlick
            readonly property real padding: 22
            readonly property real maxHeight: Math.max(160, (dialog.parent ? dialog.parent.height : 600) - 200)

            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(bodyColumn.implicitHeight + padding * 2, maxHeight)
            contentWidth: width
            contentHeight: bodyColumn.implicitHeight + padding * 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            ColumnLayout {
                id: bodyColumn
                x: bodyFlick.padding
                y: bodyFlick.padding
                width: bodyFlick.width - bodyFlick.padding * 2
                spacing: 12
            }
        }
        Rectangle {
            visible: dialog.showClose
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.hairline
        }
        AppButton {
            id: closeButton
            visible: dialog.showClose
            text: "Close"
            variant: "primary"
            Layout.alignment: Qt.AlignRight
            Layout.margins: 16
            Layout.preferredWidth: 110
            onClicked: dialog.close()
        }
    }

    onOpened: (initialFocusItem ? initialFocusItem : closeButton).forceActiveFocus()
}
