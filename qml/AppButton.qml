import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// One button for the whole app. Variants: "primary", "secondary", "quiet", "text".
Button {
    id: control

    property string variant: "secondary"
    property string iconName: ""
    readonly property bool isPrimary: variant === "primary"

    implicitHeight: variant === "text" ? 32 : Theme.controlHeight
    implicitWidth: Math.max(implicitHeight, contentItem.implicitWidth + leftPadding + rightPadding)
    leftPadding: variant === "text" ? 6 : 16
    rightPadding: variant === "text" ? 6 : 16
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : 0.45

    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }

    readonly property color labelColor: {
        if (isPrimary)
            return Theme.onPrimary
        if (variant === "text")
            return control.hovered ? Theme.primaryHover : Theme.link
        return control.hovered ? Theme.text : (variant === "quiet" ? Theme.textSecondary : Theme.text)
    }

    contentItem: RowLayout {
        spacing: 8
        IconGlyph {
            visible: control.iconName !== ""
            name: control.iconName
            size: 17
            color: control.labelColor
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            text: control.text
            color: control.labelColor
            font.pixelSize: Theme.fontBody
            font.weight: Theme.weightStrong
            font.underline: control.variant === "text" && control.hovered
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
        }
    }

    background: Item {
        Rectangle {
            id: fill
            anchors.fill: parent
            radius: Theme.radiusControl
            visible: control.variant !== "text"
            color: {
                if (control.isPrimary)
                    return control.down ? Theme.primaryPressed
                         : control.hovered ? Theme.primaryHover : Theme.primary
                if (control.variant === "quiet")
                    return control.down ? Theme.raisedHover
                         : control.hovered ? Theme.raised : "transparent"
                return control.down ? Theme.raised
                     : control.hovered ? Theme.raisedHover : Theme.raised
            }
            border.width: control.isPrimary ? 0 : 1
            border.color: control.hovered ? Theme.textSecondary : Theme.hairline

            Behavior on color { ColorAnimation { duration: Theme.durFast } }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -(Theme.focusWidth + 2)
            radius: Theme.radiusControl + Theme.focusWidth + 2
            color: "transparent"
            border.width: Theme.focusWidth
            border.color: Theme.focus
            visible: control.visualFocus
        }
    }
}
