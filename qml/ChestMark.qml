import QtQuick
import QtQuick.Shapes

// The app icon (leather backpack), dimmed, sitting on a soft halo. Used in the no-files empty state.
Item {
    implicitWidth: 150
    implicitHeight: 130

    Shape {
        anchors.centerIn: parent
        width: 150
        height: 130
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: 75; centerY: 70; centerRadius: 70
                focalX: 75; focalY: 70
                GradientStop { position: 0.0; color: Theme.tint(Theme.halo, Theme.light ? 0.18 : 0.16) }
                GradientStop { position: 1.0; color: Theme.tint(Theme.halo, 0) }
            }
            PathAngleArc { centerX: 75; centerY: 70; radiusX: 75; radiusY: 62; startAngle: 0; sweepAngle: 360 }
        }
    }

    Image {
        anchors.centerIn: parent
        width: 96
        height: 96
        source: "assets/icon-256.png"
        sourceSize: Qt.size(192, 192)
        mipmap: true
        opacity: Theme.light ? 0.8 : 0.62
    }
}
