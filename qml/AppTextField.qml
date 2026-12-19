import QtQuick
import QtQuick.Controls.Basic

// Search input with a leading magnifier and a clear button.
TextField {
    id: field

    property string iconName: "search"

    implicitHeight: Theme.controlHeight + 2
    leftPadding: iconName !== "" ? 40 : 14
    rightPadding: text.length > 0 ? 40 : 14
    color: Theme.text
    placeholderTextColor: Theme.placeholder
    selectionColor: Theme.primary
    selectedTextColor: Theme.onPrimary
    font.pixelSize: Theme.fontBody
    verticalAlignment: TextInput.AlignVCenter
    hoverEnabled: true

    background: Rectangle {
        radius: Theme.radiusControl
        color: field.hovered && !field.activeFocus ? Theme.raisedHover : Theme.raised
        border.width: field.activeFocus ? Theme.focusWidth : 1
        border.color: field.activeFocus ? Theme.focus : (field.hovered ? Theme.textSecondary : Theme.hairline)
        Behavior on color { ColorAnimation { duration: Theme.durFast } }

        IconGlyph {
            anchors.left: parent.left
            anchors.leftMargin: 13
            anchors.verticalCenter: parent.verticalCenter
            name: field.iconName
            size: 17
            color: field.activeFocus ? Theme.text : Theme.textSecondary
            visible: field.iconName !== ""
        }
    }

    AbstractButton {
        id: clear
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32
        visible: field.text.length > 0
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        onClicked: { field.clear(); field.forceActiveFocus() }

        background: Rectangle {
            radius: 6
            color: clear.hovered ? Theme.raisedHover : "transparent"
        }
        contentItem: IconGlyph {
            name: "close"
            size: 15
            color: clear.hovered ? Theme.text : Theme.textSecondary
        }
        ToolTip.visible: hovered
        ToolTip.delay: 500
        ToolTip.text: "Clear"
    }
}
