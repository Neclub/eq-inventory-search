import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// Help menu: How to use, Online guide, Themes (with swatches), Check for updates, About.
Menu {
    id: menu

    readonly property string wikiUrl: "https://github.com/Neclub/eq-offline-inventory-search/wiki"

    signal howToUseRequested()
    signal aboutRequested()
    signal updateCheckRequested()

    padding: 6
    implicitWidth: 260

    function openThemes() {
        themeMenu.popup(menu, -themeMenu.width + 6, 48)
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durFast }
        NumberAnimation { property: "scale"; from: 0.98; to: 1; duration: Theme.durFast; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durFast }
    }

    background: Rectangle {
        implicitWidth: 260
        radius: Theme.radiusControl + 2
        color: Theme.card
        border.width: 1
        border.color: Theme.hairline
    }

    AppMenuItem {
        text: "How to use"
        iconName: "help"
        onTriggered: menu.howToUseRequested()
    }

    AppMenuItem {
        text: "Online guide (wiki)"
        iconName: "external"
        onTriggered: Qt.openUrlExternally(menu.wikiUrl)
    }

    Menu {
        id: themeMenu
        title: "Themes"
        padding: 6

        background: Rectangle {
            implicitWidth: 280
            radius: Theme.radiusControl + 2
            color: Theme.card
            border.width: 1
            border.color: Theme.hairline
        }

        Instantiator {
            model: Theme.themes
            delegate: MenuItem {
                id: themeItem
                required property var modelData
                readonly property bool current: Store.theme === modelData.name

                implicitHeight: 42
                hoverEnabled: true
                text: modelData.name
                onTriggered: Store.theme = modelData.name
                indicator: Item {}

                contentItem: RowLayout {
                    spacing: 12
                    ThemeSwatch {
                        Layout.leftMargin: 4
                        theme: themeItem.modelData
                    }
                    Text {
                        text: themeItem.text
                        color: Theme.text
                        font.pixelSize: Theme.fontBody
                        font.weight: themeItem.current ? Theme.weightStrong : Theme.weightNormal
                        Layout.fillWidth: true
                    }
                    IconGlyph {
                        name: "check"
                        size: 16
                        strokeWidth: 2.6
                        color: Theme.highContrast ? Theme.link : Theme.primaryHover
                        opacity: themeItem.current ? 1 : 0
                        Layout.rightMargin: 6
                    }
                }
                background: Rectangle {
                    radius: 6
                    color: themeItem.highlighted ? Theme.rowHover : "transparent"
                }
            }
            onObjectAdded: (index, object) => themeMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => themeMenu.removeItem(object)
        }
    }

    AppMenuItem {
        text: "Check for updates"
        iconName: "download"
        onTriggered: menu.updateCheckRequested()
    }

    AppMenuItem {
        text: "About"
        iconName: "info"
        onTriggered: menu.aboutRequested()
    }

    delegate: AppMenuItem {
        iconName: "palette"
    }
}
