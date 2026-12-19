import QtQuick
import QtQuick.Layouts
import EQInventory.Backend

// Thin bar under both columns: health dot and "11 files loaded · 10,140 results".
Rectangle {
    id: strip

    implicitHeight: 42
    radius: Theme.radiusControl + 2
    color: Theme.rail
    border.width: 1
    border.color: Theme.hairline

    readonly property bool idle: Store.roster.count === 0 && Store.statusOk && !Store.busy
    readonly property color stateColor: Store.busy ? Theme.primaryHover
                                       : idle ? Theme.textSecondary
                                       : Store.statusOk ? Theme.success : Theme.warning

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 10

        Item {
            implicitWidth: 12
            implicitHeight: 12
            Rectangle {
                id: pulse
                anchors.centerIn: parent
                width: 12
                height: 12
                radius: 6
                color: strip.stateColor
                opacity: 0
                SequentialAnimation on scale {
                    running: Store.busy && !Store.reduceMotion
                    loops: Animation.Infinite
                    NumberAnimation { from: 1; to: 2.2; duration: 900; easing.type: Easing.OutCubic }
                }
                SequentialAnimation on opacity {
                    running: Store.busy && !Store.reduceMotion
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.5; to: 0; duration: 900; easing.type: Easing.OutCubic }
                }
            }
            Rectangle {
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                color: strip.stateColor
                Behavior on color { ColorAnimation { duration: Theme.durMed } }
            }
        }

        Text {
            text: Store.statusText
            color: strip.idle ? Theme.textSecondary : (Store.statusOk || Store.busy ? Theme.text : Theme.warning)
            font.pixelSize: Theme.fontBody
            font.features: ({ "tnum": 1 })
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Text {
            text: "Theme: " + Theme.current.name
            color: Theme.textSecondary
            font.pixelSize: Theme.fontBody
        }
    }
}
