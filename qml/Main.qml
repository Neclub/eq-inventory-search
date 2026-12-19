import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import QtQuick.Layouts
import EQInventory.Backend

ApplicationWindow {
    id: window

    width: 1400
    height: 880
    minimumWidth: 1080
    minimumHeight: 660
    visible: true
    title: "EQ Offline Inventory Search v" + Store.version
    color: Theme.canvasBottom

    font.pixelSize: Theme.fontBody

    function showHelp() { helpDialog.open() }
    function showThemeMenu() { header.openThemeMenu() }
    function showThemePicker() { header.openThemePicker() }

    palette.toolTipBase: Theme.card
    palette.toolTipText: Theme.text

    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.canvasTop }
            GradientStop { position: 1.0; color: Theme.canvasBottom }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.pagePadding
        spacing: Theme.gap

        AppHeader {
            id: header
            Layout.fillWidth: true
            onHowToUseRequested: helpDialog.open()
            onAboutRequested: aboutDialog.open()
            onUpdateCheckRequested: Updater.checkForUpdates(true)
        }

        RowLayout {
            spacing: Theme.gap
            Layout.fillWidth: true
            Layout.fillHeight: true

            Card {
                id: rail
                fill: Theme.rail
                padding: 0
                Layout.preferredWidth: Theme.railWidth
                Layout.fillHeight: true

                ScrollView {
                    id: railScroll
                    anchors.fill: parent
                    anchors.margins: 1
                    clip: true
                    contentWidth: availableWidth
                    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                    // Character chips and filters are always fully shown; the rail
                    // scrolls only when they do not fit the window height.
                    ColumnLayout {
                        width: railScroll.availableWidth
                        height: Math.max(railScroll.availableHeight, implicitHeight)
                        spacing: 0

                        RosterPanel {
                            Layout.fillWidth: true
                            Layout.margins: Theme.pagePadding - 2
                            Layout.bottomMargin: Theme.pagePadding
                            onAddFilesRequested: fileDialog.open()
                            onAddFolderRequested: folderDialog.open()
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 1
                            color: Theme.hairline
                        }
                        FilterPanel {
                            id: filters
                            Layout.fillWidth: true
                            Layout.margins: Theme.pagePadding - 2
                            Layout.topMargin: Theme.pagePadding
                        }
                        Item {
                            Layout.fillHeight: true
                        }
                    }
                }
            }

            ResultsCard {
                id: results
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }

        StatusStrip {
            Layout.fillWidth: true
        }
    }

    FileDialog {
        id: fileDialog
        title: "Add EverQuest inventory files"
        fileMode: FileDialog.OpenFiles
        currentFolder: Store.lastFolder
        nameFilters: ["EverQuest inventory dumps (*-Inventory.txt *-RealEstate.txt)"]
        onAccepted: Store.addFiles(selectedFiles)
    }

    FolderDialog {
        id: folderDialog
        title: "Choose your EverQuest folder"
        currentFolder: Store.lastFolder
        onAccepted: Store.addFolder(selectedFolder)
    }

    DialogCard {
        id: helpDialog
        title: "How to use"
        width: Math.min(640, (parent ? parent.width : 640) - 80)

        Text {
            text: "1. Get your files out of EverQuest"
            color: Theme.text
            font.pixelSize: Theme.fontBody
            font.weight: Theme.weightStrong
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
        Text {
            text: "Log in each character and type these commands in the chat box. Enter only one command at a time: " +
                  "send the first, then the second. Use Copy, then paste into the game with Ctrl+V."
            color: Theme.text
            font.pixelSize: Theme.fontBody
            wrapMode: Text.WordWrap
            lineHeight: 1.2
            Layout.fillWidth: true
        }
        CommandCopyRow {
            command: "/outputfile inventory"
            Layout.fillWidth: true
        }
        CommandCopyRow {
            command: "/outputfile realestate"
            Layout.fillWidth: true
        }
        Text {
            text: "The files are saved in your EverQuest folder as <b>Name_server-Inventory.txt</b> and " +
                  "<b>Name_server-RealEstate.txt</b>. Skip the second command if the character has no housing."
            textFormat: Text.StyledText
            color: Theme.textSecondary
            font.pixelSize: Theme.fontBody
            wrapMode: Text.WordWrap
            lineHeight: 1.2
            Layout.fillWidth: true
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: tipText.implicitHeight + 24
            radius: Theme.radiusControl
            color: Theme.chipOn
            border.width: 1
            border.color: Theme.tint(Theme.primary, 0.6)

            Text {
                id: tipText
                anchors.fill: parent
                anchors.margins: 12
                textFormat: Text.StyledText
                text: "<b>Tip:</b> make a social hotkey for each command so it is one click on every character. " +
                      "Press Ctrl+O in game to open the Socials tab, right-click an empty social, name it, " +
                      "and type the command on line 1. Then drag the social onto a hotbar button."
                color: Theme.text
                font.pixelSize: Theme.fontBody
                wrapMode: Text.WordWrap
                lineHeight: 1.2
            }
        }

        Text {
            text: "2. Load them here, then search"
            color: Theme.text
            font.pixelSize: Theme.fontBody
            font.weight: Theme.weightStrong
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            Layout.topMargin: 6
        }
        Repeater {
            model: [
                { head: "Load", body: "Add Folder picks the newest dump for every character in your EverQuest folder. Add Files loads only the files you choose." },
                { head: "Search", body: "Filter by item name, exact item ID, server, location, and slot. Click a character chip to hide or show it; right-click a chip for Show only or Remove." },
                { head: "Copy", body: "Click an Item Name to copy it, then paste it into the in-game search." },
                { head: "Inspect", body: "Click an Item ID, press Inspect, or double-click a row to open the item on EQResource." }
            ]
            delegate: RowLayout {
                required property var modelData
                spacing: 12
                Layout.fillWidth: true
                Rectangle {
                    implicitWidth: 8
                    implicitHeight: 8
                    radius: 4
                    color: Theme.highContrast ? Theme.link : Theme.primary
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: 8
                }
                Text {
                    textFormat: Text.StyledText
                    text: "<b>" + modelData.head + "</b> — " + modelData.body
                    color: Theme.text
                    font.pixelSize: Theme.fontBody
                    wrapMode: Text.WordWrap
                    lineHeight: 1.2
                    Layout.fillWidth: true
                }
            }
        }
    }

    UpdateDialog {
        id: updateDialog
    }

    Connections {
        target: Updater
        function onDialogRequested() { updateDialog.open() }
    }

    DialogCard {
        id: aboutDialog
        title: "About"

        RowLayout {
            spacing: 18
            Layout.fillWidth: true
            Image {
                source: "assets/icon-256.png"
                sourceSize: Qt.size(160, 160)
                Layout.preferredWidth: 80
                Layout.preferredHeight: 80
                mipmap: true
            }
            ColumnLayout {
                spacing: 4
                Layout.fillWidth: true
                Text {
                    text: "EQ Offline Inventory Search"
                    color: Theme.text
                    font.pixelSize: Theme.fontHeading
                    font.weight: Theme.weightStrong
                }
                Text {
                    text: "Version " + Store.version
                    color: Theme.textSecondary
                    font.pixelSize: Theme.fontBody
                }
                Text {
                    text: "Search every character's EverQuest inventory dumps without logging them in. Everything stays on this PC. The only network use is item links to EQResource, the check for a newer version on GitHub, and opening the online guide."
                    color: Theme.text
                    font.pixelSize: Theme.fontBody
                    wrapMode: Text.WordWrap
                    lineHeight: 1.2
                    Layout.fillWidth: true
                    Layout.topMargin: 6
                }
            }
        }
    }

    Shortcut {
        sequences: [StandardKey.Find]
        onActivated: filters.focusSearch()
    }
    Shortcut {
        sequence: "Ctrl+O"
        onActivated: fileDialog.open()
    }
    Shortcut {
        sequence: "Ctrl+Shift+O"
        onActivated: folderDialog.open()
    }
    Shortcut {
        sequence: "F1"
        onActivated: helpDialog.open()
    }
}
