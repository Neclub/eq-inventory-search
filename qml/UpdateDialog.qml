import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import EQInventory.Backend

// The update prompt: asks before downloading, shows progress, then installs and reopens the app.
// It follows Updater.state ("checking", "available", "downloading", "installing", "upToDate", "failed").
DialogCard {
    id: dialog

    // The last answer worth showing, so the card does not go blank while it fades out.
    property string shownState: "checking"

    readonly property bool working: shownState === "downloading" || shownState === "installing"

    showClose: false
    initialFocusItem: primaryButton.visible ? primaryButton : secondaryButton
    closePolicy: working ? Popup.NoAutoClose : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)

    title: {
        switch (shownState) {
        case "checking": return "Checking for updates"
        case "available": return "Update available"
        case "downloading": return "Downloading update"
        case "installing": return "Installing update"
        case "upToDate": return "You're up to date"
        default: return "Update problem"
        }
    }

    Connections {
        target: Updater
        function onStateChanged() {
            if (Updater.state !== "idle") {
                dialog.shownState = Updater.state
                // Keyboard focus follows the main button as the dialog moves from step to step.
                Qt.callLater(function () {
                    if (dialog.opened)
                        (primaryButton.visible ? primaryButton : secondaryButton).forceActiveFocus()
                })
            }
        }
    }

    // Dismissing an answer (Esc, outside click, a button) puts the updater back to idle.
    onClosed: {
        if (Updater.state === "available" || Updater.state === "upToDate" || Updater.state === "failed")
            Updater.cancel()
    }

    // --- Message text ---------------------------------------------------------------------------
    Text {
        visible: dialog.shownState === "checking"
        text: "Asking GitHub for the newest version…"
        color: Theme.text
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }
    Text {
        visible: dialog.shownState === "available"
        textFormat: Text.StyledText
        text: "<b>Version " + Updater.availableVersion + "</b> is ready. You have version " +
              Updater.currentVersion + "."
        color: Theme.text
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        lineHeight: 1.2
        Layout.fillWidth: true
    }
    Text {
        visible: dialog.shownState === "available"
        text: "Download and install it now? The app will close, update itself, and open again. " +
              "Your loaded files and settings are kept."
        color: Theme.textSecondary
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        lineHeight: 1.2
        Layout.fillWidth: true
    }
    Text {
        visible: dialog.shownState === "downloading"
        text: "Downloading version " + Updater.availableVersion + "… " + Math.round(Updater.progress * 100) + "%"
        color: Theme.text
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }
    Rectangle {
        visible: dialog.shownState === "downloading"
        implicitHeight: 14
        radius: 7
        color: Theme.raised
        border.width: 1
        border.color: Theme.highContrast ? Theme.text : Theme.hairline
        Layout.fillWidth: true

        Accessible.role: Accessible.ProgressBar
        Accessible.name: "Download progress"

        Rectangle {
            width: Math.max(parent.height, (parent.width - 2) * Updater.progress)
            x: 1
            y: 1
            height: parent.height - 2
            radius: height / 2
            color: Theme.highContrast ? Theme.link : Theme.primary
            visible: Updater.progress > 0
        }
    }
    Text {
        visible: dialog.shownState === "installing"
        text: "The download is checked and ready. The app will close now, update, and open again in a moment."
        color: Theme.text
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        lineHeight: 1.2
        Layout.fillWidth: true
    }
    Text {
        visible: dialog.shownState === "upToDate"
        text: "You have the newest version (" + Updater.currentVersion + ")."
        color: Theme.text
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }
    Text {
        visible: dialog.shownState === "failed"
        text: Updater.message
        color: Theme.text
        font.pixelSize: Theme.fontBody
        wrapMode: Text.WordWrap
        lineHeight: 1.2
        Layout.fillWidth: true
    }

    // --- Buttons ---------------------------------------------------------------------------------
    RowLayout {
        spacing: 12
        Layout.fillWidth: true
        Layout.topMargin: 6

        AppButton {
            id: whatsNewButton
            variant: "text"
            text: "What's new"
            visible: (dialog.shownState === "available" || dialog.shownState === "failed")
                     && Updater.releaseUrl.toString() !== ""
            onClicked: Qt.openUrlExternally(Updater.releaseUrl)
        }
        Item { Layout.fillWidth: true }
        AppButton {
            id: secondaryButton
            visible: dialog.shownState === "available" || dialog.shownState === "downloading"
            text: dialog.shownState === "downloading" ? "Cancel" : "Not now"
            Layout.preferredWidth: 110
            onClicked: {
                Updater.cancel()
                dialog.close()
            }
        }
        AppButton {
            id: primaryButton
            variant: "primary"
            visible: dialog.shownState === "available" || dialog.shownState === "checking"
                     || dialog.shownState === "upToDate" || dialog.shownState === "failed"
            text: dialog.shownState === "available" ? "Download and install" : "Close"
            Layout.preferredWidth: dialog.shownState === "available" ? 190 : 110
            onClicked: {
                if (dialog.shownState === "available") {
                    Updater.downloadAndInstall()
                } else {
                    dialog.close()
                }
            }
        }
    }
}
