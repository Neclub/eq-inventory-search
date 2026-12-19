import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// An in-game command with a Copy button, for pasting into the EverQuest chat box.
RowLayout {
    id: row

    required property string command
    property string hint: ""

    spacing: 10

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Theme.controlHeight
        radius: Theme.radiusControl
        color: Theme.raised
        border.width: 1
        border.color: Theme.hairline

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            text: row.command
            color: Theme.text
            font.family: "Consolas"
            font.pixelSize: Theme.fontBody
            font.weight: Theme.weightStrong
            elide: Text.ElideRight
        }
    }

    AppButton {
        id: copyButton
        property bool copied: false
        text: copied ? "Copied" : "Copy"
        iconName: copied ? "check" : "copy"
        variant: copied ? "secondary" : "primary"
        Layout.preferredWidth: 112
        Accessible.name: "Copy command " + row.command
        onClicked: {
            Store.copyText(row.command, false)
            copied = true
            resetTimer.restart()
        }

        Timer {
            id: resetTimer
            interval: 1800
            onTriggered: copyButton.copied = false
        }
    }
}
