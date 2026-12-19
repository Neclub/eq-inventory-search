import QtQuick
import QtQuick.Layouts

// Centered message for an empty results area. Fades in when shown.
Item {
    id: state

    property string title: ""
    property string message: ""
    property string iconName: ""
    property bool showChest: false
    property string actionText: ""
    signal actionTriggered()

    opacity: visible ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durMed; easing.type: Easing.OutCubic } }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 40, 440)
        spacing: 12

        ChestMark {
            visible: state.showChest
            Layout.alignment: Qt.AlignHCenter
        }
        Rectangle {
            visible: !state.showChest && state.iconName !== ""
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 72
            implicitHeight: 72
            radius: 36
            color: Theme.raised
            border.width: 1
            border.color: Theme.hairline
            IconGlyph {
                anchors.centerIn: parent
                name: state.iconName
                size: 30
                strokeWidth: 1.8
                color: Theme.textSecondary
            }
        }
        Text {
            visible: state.title !== ""
            text: state.title
            color: Theme.text
            font.pixelSize: Theme.fontHeading
            font.weight: Theme.weightStrong
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            Layout.topMargin: 6
        }
        Text {
            visible: state.message !== ""
            text: state.message
            color: Theme.textSecondary
            font.pixelSize: Theme.fontBody
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            lineHeight: 1.15
            Layout.fillWidth: true
        }
        AppButton {
            visible: state.actionText !== ""
            text: state.actionText
            variant: "text"
            Layout.alignment: Qt.AlignHCenter
            onClicked: state.actionTriggered()
        }
    }
}
