import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property color color: "#ffffff"
    property real iconHeight: 16
    property real strokeWidth: 1.6

    readonly property real svgWidth: 23.538
    readonly property real svgHeight: 16.0
    readonly property real iconScale: iconHeight / svgHeight
    readonly property real scaledStroke: strokeWidth / iconScale

    implicitWidth: svgWidth * iconScale
    implicitHeight: iconHeight

    Shape {
        width: root.svgWidth
        height: root.svgHeight
        transformOrigin: Item.TopLeft
        scale: root.iconScale
        preferredRendererType: Shape.CurveRenderer

        // Left circle + downward-right stub
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.scaledStroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathAngleArc {
                centerX: 4.282
                centerY: 4.256
                radiusX: 3.205
                radiusY: 3.205
                startAngle: 45
                sweepAngle: 270
            }

            PathLine {
                x: 9.503
                y: 4.944
            }
        }

        // Right circle + diagonal bridge + bottom circle
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.scaledStroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathAngleArc {
                centerX: 19.256
                centerY: 4.256
                radiusX: 3.205
                radiusY: 3.205
                startAngle: 135
                sweepAngle: -270
            }

            PathLine {
                x: 9.503
                y: 9.478
            }

            PathAngleArc {
                centerX: 11.769
                centerY: 11.744
                radiusX: 3.205
                radiusY: 3.205
                startAngle: 225
                sweepAngle: -270
                moveToStart: false
            }
        }

        // Top triangle
        ShapePath {
            strokeWidth: -1
            fillColor: root.color

            startX: 8.564
            startY: 0

            PathLine {
                x: 14.974
                y: 0
            }

            PathLine {
                x: 11.769
                y: 3.179
            }

            PathLine {
                x: 8.564
                y: 0
            }
        }
    }
}
