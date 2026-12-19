import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Shapes
import EQInventory.Backend

// Icon with gold halo, title, version pill, subtitle, theme picker, Help.
RowLayout {
    id: header

    signal howToUseRequested()
    signal aboutRequested()
    signal updateCheckRequested()

    spacing: 16

    function openThemeMenu() {
        helpMenu.popup(helpButton, helpButton.width - helpMenu.width, helpButton.height + 6)
        helpMenu.openThemes()
    }
    function openThemePicker() {
        themePicker.popup.open()
    }

    Item {
        implicitWidth: 56
        implicitHeight: 56

        Shape {
            anchors.centerIn: parent
            width: 84
            height: 84
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "transparent"
                fillGradient: RadialGradient {
                    centerX: 42; centerY: 42; centerRadius: 42
                    focalX: 42; focalY: 42
                    GradientStop { position: 0.0; color: Theme.tint(Theme.halo, Theme.light ? 0.28 : 0.34) }
                    GradientStop { position: 0.55; color: Theme.tint(Theme.halo, Theme.light ? 0.08 : 0.1) }
                    GradientStop { position: 1.0; color: Theme.tint(Theme.halo, 0) }
                }
                PathAngleArc { centerX: 42; centerY: 42; radiusX: 42; radiusY: 42; startAngle: 0; sweepAngle: 360 }
            }
        }

        Image {
            anchors.centerIn: parent
            width: 46
            height: 46
            source: "assets/icon-256.png"
            sourceSize: Qt.size(128, 128)
            smooth: true
            mipmap: true
        }
    }

    ColumnLayout {
        spacing: 2
        Layout.alignment: Qt.AlignVCenter

        RowLayout {
            spacing: 10
            Text {
                text: "EQ Offline Inventory Search"
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Theme.weightStrong
            }
            Rectangle {
                implicitWidth: versionText.implicitWidth + 16
                implicitHeight: 22
                radius: 11
                color: Theme.chipOn
                border.width: 1
                border.color: Theme.tint(Theme.primary, 0.6)
                Text {
                    id: versionText
                    anchors.centerIn: parent
                    text: "v" + Store.version
                    color: Theme.highContrast ? Theme.link : Theme.text
                    font.pixelSize: Theme.fontSmall
                    font.weight: Theme.weightStrong
                }
            }
        }
        Text {
            text: "Search offline inventory log files"
            color: Theme.textSecondary
            font.pixelSize: Theme.fontBody - 1
        }
    }

    Item { Layout.fillWidth: true }

    ThemePicker {
        id: themePicker
        Layout.alignment: Qt.AlignVCenter
    }

    AppButton {
        id: helpButton
        Layout.alignment: Qt.AlignVCenter
        text: "Help"
        iconName: "help"
        variant: "quiet"
        onClicked: helpMenu.popup(helpButton, helpButton.width - helpMenu.width, helpButton.height + 6)

        HelpMenu {
            id: helpMenu
            onHowToUseRequested: header.howToUseRequested()
            onAboutRequested: header.aboutRequested()
            onUpdateCheckRequested: header.updateCheckRequested()
        }
    }
}
