import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

// A location filter toggle. Shows a check when on, so state never relies on color alone.
AbstractButton {
    id: chip

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitHeight: 32
    implicitWidth: row.implicitWidth + 24

    scale: down ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }

    contentItem: Item {
        RowLayout {
            id: row
            anchors.centerIn: parent
            spacing: 6

            IconGlyph {
                name: "check"
                size: 15
                strokeWidth: 2.6
                color: Theme.highContrast ? Theme.link : Theme.primaryHover
                visible: chip.checked
                Layout.alignment: Qt.AlignVCenter
            }
            Text {
                text: chip.text
                color: chip.checked || chip.hovered ? Theme.text : Theme.textSecondary
                font.pixelSize: Theme.fontBody
                font.weight: chip.checked ? Theme.weightStrong : Theme.weightNormal
                Layout.alignment: Qt.AlignVCenter
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
            }
        }
    }

    background: Item {
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: chip.checked ? Theme.chipOn : (chip.hovered ? Theme.raisedHover : Theme.raised)
            border.width: chip.checked && Theme.highContrast ? 2 : 1
            border.color: chip.checked ? (Theme.highContrast ? Theme.link : Theme.primary) : Theme.hairline
            Behavior on color { ColorAnimation { duration: Theme.durMed } }
            Behavior on border.color { ColorAnimation { duration: Theme.durMed } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -(Theme.focusWidth + 2)
            radius: height / 2
            color: "transparent"
            border.width: Theme.focusWidth
            border.color: Theme.focus
            visible: chip.visualFocus
        }
    }
}
