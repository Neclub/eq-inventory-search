pragma Singleton
import QtQuick
import EQInventory.Backend

// Every color the screens use. A theme is a row in `themes`; screens read the
// tokens below, so switching themes repaints everything with one layout.
QtObject {
    id: theme

    readonly property var themes: [
        {
            name: "Night Ledger", light: false,
            canvasTop: "#0A1020", canvasBottom: "#070B14",
            rail: "#0E1522", card: "#121A2B", raised: "#182236", raisedHover: "#1F2B43",
            hairline: "#2C3C58", cardEdge: "#24324C",
            text: "#F4F7FB", textSecondary: "#B7C3D6", placeholder: "#94A3BB",
            kicker: "#C4B5FD",
            primary: "#4C8DFF", primaryHover: "#6BA1FF", primaryPressed: "#3A78E6", onPrimary: "#FFFFFF",
            success: "#3DDC97", warning: "#F5C16C", danger: "#FF7A85", link: "#9BD4FF",
            rowHover: "#1E2A44", rowSelected: "#1E3A5F", zebra: "#141D30",
            focus: "#4C8DFF", halo: "#F2C14E"
        },
        {
            name: "Ember Vault", light: false,
            canvasTop: "#150F0C", canvasBottom: "#0E0A08",
            rail: "#18110D", card: "#1D1511", raised: "#281D16", raisedHover: "#33251C",
            hairline: "#4A362B", cardEdge: "#3A2A21",
            text: "#FBF5EF", textSecondary: "#D9C6B6", placeholder: "#B49F8E",
            kicker: "#F2C46B",
            primary: "#E8914F", primaryHover: "#F0A469", primaryPressed: "#D27A38", onPrimary: "#1B0F07",
            success: "#5FD39A", warning: "#F5C16C", danger: "#FF8A80", link: "#F7C58A",
            rowHover: "#2C2019", rowSelected: "#46301F", zebra: "#211812",
            focus: "#F2C46B", halo: "#F2A54E"
        },
        {
            name: "Ash", light: false,
            canvasTop: "#131315", canvasBottom: "#0D0D0E",
            rail: "#161618", card: "#1B1B1E", raised: "#25252A", raisedHover: "#2E2E34",
            hairline: "#3D3D44", cardEdge: "#303036",
            text: "#F5F5F7", textSecondary: "#C6C8CF", placeholder: "#A2A5AE",
            kicker: "#DADDE3",
            primary: "#3B82F6", primaryHover: "#5A97F8", primaryPressed: "#2C6FDE", onPrimary: "#FFFFFF",
            success: "#4ADE80", warning: "#FACC15", danger: "#F87171", link: "#8EC5FF",
            rowHover: "#28282E", rowSelected: "#1F3554", zebra: "#1F1F23",
            focus: "#5A97F8", halo: "#E9C46A"
        },
        {
            name: "Frost", light: false,
            canvasTop: "#08111D", canvasBottom: "#050A12",
            rail: "#0B1622", card: "#0F1C2A", raised: "#152637", raisedHover: "#1B3146",
            hairline: "#2A435A", cardEdge: "#1F3549",
            text: "#F2FAFF", textSecondary: "#B8D1E2", placeholder: "#8FAEC4",
            kicker: "#8FE3FF",
            primary: "#5CC8F0", primaryHover: "#7AD5F5", primaryPressed: "#3FB4E0", onPrimary: "#04131D",
            success: "#5EEAD4", warning: "#FCD34D", danger: "#FF8FA3", link: "#A8EBFF",
            rowHover: "#17304A", rowSelected: "#173F5E", zebra: "#122233",
            focus: "#8FE3FF", halo: "#BFE9FF"
        },
        {
            name: "Verdant", light: false,
            canvasTop: "#0A130E", canvasBottom: "#060C09",
            rail: "#0D1712", card: "#111D17", raised: "#18291F", raisedHover: "#1F3428",
            hairline: "#2D4738", cardEdge: "#23392C",
            text: "#F1FAF4", textSecondary: "#BCD6C5", placeholder: "#93B29E",
            kicker: "#A7E8BD",
            primary: "#4CB872", primaryHover: "#63C886", primaryPressed: "#3AA35F", onPrimary: "#04140A",
            success: "#6EE7B7", warning: "#F2C46B", danger: "#FF8A8A", link: "#9BE7B8",
            rowHover: "#1A2E23", rowSelected: "#1D4231", zebra: "#14231B",
            focus: "#7FDCA0", halo: "#D9E88A"
        },
        {
            name: "Royal", light: false,
            canvasTop: "#0F0C25", canvasBottom: "#0A0818",
            rail: "#120F2A", card: "#171334", raised: "#211C46", raisedHover: "#2A2456",
            hairline: "#3D3469", cardEdge: "#2F2856",
            text: "#F6F3FF", textSecondary: "#CCC4EA", placeholder: "#A69DC9",
            kicker: "#D3C4FF",
            primary: "#E7B84A", primaryHover: "#F0C865", primaryPressed: "#D3A232", onPrimary: "#1A1204",
            success: "#6EE7B7", warning: "#FDBA74", danger: "#FF8FA3", link: "#F5D58A",
            rowHover: "#262050", rowSelected: "#352B63", zebra: "#1C1840",
            focus: "#F0C865", halo: "#F0C865"
        },
        {
            name: "Dusk Rose", light: false,
            canvasTop: "#180E16", canvasBottom: "#120A10",
            rail: "#1B0F19", card: "#22131F", raised: "#2E1B2A", raisedHover: "#3A2236",
            hairline: "#523349", cardEdge: "#40283A",
            text: "#FFF4F8", textSecondary: "#E5C7D5", placeholder: "#C0A0B0",
            kicker: "#F5B5CB",
            primary: "#E7739B", primaryHover: "#EE8DAE", primaryPressed: "#D45C86", onPrimary: "#1E0710",
            success: "#6EE7B7", warning: "#FCD34D", danger: "#FF9AA2", link: "#FFB8CF",
            rowHover: "#36202F", rowSelected: "#4C2642", zebra: "#291826",
            focus: "#FFB8CF", halo: "#F7B9A0"
        },
        {
            name: "Parchment", light: true,
            canvasTop: "#F5EDDF", canvasBottom: "#ECE1CC",
            rail: "#FBF6EC", card: "#FFFDF8", raised: "#F4EBDC", raisedHover: "#EDE1CC",
            hairline: "#D6C4A3", cardEdge: "#FFFFFF",
            text: "#24180C", textSecondary: "#56412B", placeholder: "#7A6448",
            kicker: "#8A5A1C",
            primary: "#8A5A1C", primaryHover: "#9E6A26", primaryPressed: "#74490F", onPrimary: "#FFFFFF",
            success: "#1F7A4A", warning: "#9A5B00", danger: "#B3261E", link: "#1D4E89",
            rowHover: "#F3E8D3", rowSelected: "#E9D6AE", zebra: "#FBF5EA",
            focus: "#1D4E89", halo: "#E0A526"
        },
        {
            name: "Daylight", light: true,
            canvasTop: "#F1F4F8", canvasBottom: "#E6EAF1",
            rail: "#F9FAFC", card: "#FFFFFF", raised: "#F1F4F8", raisedHover: "#E6EBF2",
            hairline: "#C9D2DF", cardEdge: "#FFFFFF",
            text: "#0F172A", textSecondary: "#3C475B", placeholder: "#5F6B80",
            kicker: "#5B3FD1",
            primary: "#1F5FD6", primaryHover: "#2D6EE6", primaryPressed: "#174CB0", onPrimary: "#FFFFFF",
            success: "#13804B", warning: "#9A5B00", danger: "#B91C1C", link: "#1A56C4",
            rowHover: "#EEF3FB", rowSelected: "#D7E4FA", zebra: "#F7F9FC",
            focus: "#1F5FD6", halo: "#E0A526"
        },
        {
            name: "High Contrast", light: false,
            canvasTop: "#000000", canvasBottom: "#000000",
            rail: "#000000", card: "#000000", raised: "#0D0D0D", raisedHover: "#1F1F1F",
            hairline: "#FFFFFF", cardEdge: "#FFFFFF",
            text: "#FFFFFF", textSecondary: "#F0F0F0", placeholder: "#E0E0E0",
            kicker: "#FFFF00",
            primary: "#FFFFFF", primaryHover: "#FFFF00", primaryPressed: "#E0E0E0", onPrimary: "#000000",
            success: "#00FF7F", warning: "#FFD700", danger: "#FF6B6B", link: "#FFFF00",
            rowHover: "#1F1F1F", rowSelected: "#333300", zebra: "#0A0A0A",
            focus: "#FFFF00", halo: "#FFD700"
        }
    ]

    readonly property var names: themes.map(t => t.name)
    readonly property var current: themes.find(t => t.name === Store.theme) ?? themes[0]

    readonly property bool light: current.light
    readonly property bool highContrast: current.name === "High Contrast"

    readonly property color canvasTop: current.canvasTop
    readonly property color canvasBottom: current.canvasBottom
    readonly property color rail: current.rail
    readonly property color card: current.card
    readonly property color raised: current.raised
    readonly property color raisedHover: current.raisedHover
    readonly property color hairline: current.hairline
    readonly property color cardEdge: current.cardEdge
    readonly property color text: current.text
    readonly property color textSecondary: current.textSecondary
    readonly property color placeholder: current.placeholder
    readonly property color kicker: current.kicker
    readonly property color primary: current.primary
    readonly property color primaryHover: current.primaryHover
    readonly property color primaryPressed: current.primaryPressed
    readonly property color onPrimary: current.onPrimary
    readonly property color success: current.success
    readonly property color warning: current.warning
    readonly property color danger: current.danger
    readonly property color link: current.link
    readonly property color rowHover: current.rowHover
    readonly property color rowSelected: current.rowSelected
    readonly property color zebra: current.zebra
    readonly property color focus: current.focus
    readonly property color halo: current.halo
    readonly property color scrim: light ? Qt.rgba(0.06, 0.08, 0.12, 0.45) : Qt.rgba(0, 0, 0, 0.62)
    readonly property color chipOn: highContrast ? "#000000" : tint(primary, light ? 0.14 : 0.2)
    readonly property color shadow: light ? Qt.rgba(0.1, 0.12, 0.2, 0.12) : Qt.rgba(0, 0, 0, 0.45)

    // Type. 15px is the floor for anything the user has to read.
    readonly property int fontTitle: 22
    readonly property int fontHeading: 18
    readonly property int fontBody: 15
    readonly property int fontSmall: 13
    readonly property int weightNormal: Font.Normal
    readonly property int weightStrong: Font.DemiBold

    // Shape and spacing (8px grid).
    readonly property int radiusCard: 12
    readonly property int radiusControl: 8
    readonly property int pagePadding: 20
    readonly property int railWidth: 360
    readonly property int gap: 16
    readonly property int controlHeight: 38
    readonly property int rowHeight: 40
    readonly property int focusWidth: highContrast ? 3 : 2

    // Motion. Zero when Windows is set to reduce animation.
    readonly property int durFast: Store.reduceMotion ? 0 : 140
    readonly property int durMed: Store.reduceMotion ? 0 : 200

    function tint(c, alpha) {
        return Qt.rgba(c.r, c.g, c.b, alpha)
    }
}
