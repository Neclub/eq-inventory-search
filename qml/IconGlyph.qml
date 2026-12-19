import QtQuick
import QtQuick.Shapes

// Line icons drawn as vector paths on a 24x24 grid, so they stay sharp at any scale.
Item {
    id: glyph

    property string name: "search"
    property color color: Theme.text
    property real size: 18
    property real strokeWidth: 2

    implicitWidth: size
    implicitHeight: size

    readonly property var paths: ({
        "folder": "M20 20 a2 2 0 0 0 2 -2 V8 a2 2 0 0 0 -2 -2 h-7.9 a2 2 0 0 1 -1.69 -0.9 L9.6 3.9 A2 2 0 0 0 7.93 3 H4 a2 2 0 0 0 -2 2 v13 a2 2 0 0 0 2 2 Z",
        "filePlus": "M15 2 H6 a2 2 0 0 0 -2 2 v16 a2 2 0 0 0 2 2 h12 a2 2 0 0 0 2 -2 V7 Z M14 2 v4 a2 2 0 0 0 2 2 h4 M9 15 h6 M12 12 v6",
        "search": "M21 21 L16.65 16.65 M19 11 a8 8 0 1 1 -16 0 a8 8 0 1 1 16 0",
        "close": "M18 6 L6 18 M6 6 L18 18",
        "chevronDown": "M6 9 L12 15 L18 9",
        "chevronUp": "M18 15 L12 9 L6 15",
        "check": "M20 6 L9 17 L4 12",
        "help": "M22 12 a10 10 0 1 1 -20 0 a10 10 0 1 1 20 0 M9.09 9 a3 3 0 0 1 5.83 1 c0 2 -3 3 -3 3 M12 17 h0.01",
        "info": "M22 12 a10 10 0 1 1 -20 0 a10 10 0 1 1 20 0 M12 16 v-4 M12 8 h0.01",
        "external": "M15 3 h6 v6 M10 14 L21 3 M18 13 v6 a2 2 0 0 1 -2 2 H5 a2 2 0 0 1 -2 -2 V8 a2 2 0 0 1 2 -2 h6",
        "palette": "M12 22 a10 10 0 1 1 10 -10 c0 2.5 -2 4 -4.5 4 H16 a2 2 0 0 0 -1.5 3.3 A2 2 0 0 1 12 22 Z M7.5 10.5 h0.01 M12 7.5 h0.01 M16.5 10.5 h0.01",
        "reset": "M3 12 a9 9 0 1 0 9 -9 a9.75 9.75 0 0 0 -6.74 2.74 L3 8 M3 3 v5 h5",
        "copy": "M20 9 h-9 a2 2 0 0 0 -2 2 v9 a2 2 0 0 0 2 2 h9 a2 2 0 0 0 2 -2 v-9 a2 2 0 0 0 -2 -2 Z M5 15 H4 a2 2 0 0 1 -2 -2 V4 a2 2 0 0 1 2 -2 h9 a2 2 0 0 1 2 2 v1",
        "trash": "M3 6 h18 M19 6 v14 a2 2 0 0 1 -2 2 H7 a2 2 0 0 1 -2 -2 V6 M8 6 V4 a2 2 0 0 1 2 -2 h4 a2 2 0 0 1 2 2 v2",
        "arrowRight": "M5 12 h14 M12 5 l7 7 l-7 7",
        "users": "M16 21 v-2 a4 4 0 0 0 -4 -4 H6 a4 4 0 0 0 -4 4 v2 M13 7 a4 4 0 1 1 -8 0 a4 4 0 1 1 8 0 M22 21 v-2 a4 4 0 0 0 -3 -3.87 M16 3.13 a4 4 0 0 1 0 7.75",
        "filter": "M22 3 H2 l8 9.46 V19 l4 2 v-8.54 Z",
        "download": "M21 15 v4 a2 2 0 0 1 -2 2 H5 a2 2 0 0 1 -2 -2 v-4 M7 10 l5 5 l5 -5 M12 15 V3"
    })

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: glyph.size / 24
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: glyph.color
            strokeWidth: glyph.strokeWidth
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: glyph.paths[glyph.name] ?? "" }
        }
    }
}
