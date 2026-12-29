import QtQuick
import QtQuick.Shapes

// The Rio Shell mark: a 3-in-1 geometric "RiO" monogram by ZenyxSA.
// Fuses the bold "R", vertical "i" with jewel dot, and framing orbital "O" ring
// into one cohesive vector mark that adapts to the active light or dark theme.
Item {
    id: root
    property real implicitSize: 48
    property color ink: "#f1efe9"
    property color accent: "#ffb224"
    implicitWidth: implicitSize
    implicitHeight: implicitSize

    readonly property real u: Math.min(width, height) / 320

    Shape {
        width: 320 * root.u
        height: 320 * root.u
        anchors.centerIn: parent
        preferredRendererType: Shape.CurveRenderer

        // Outer "O" — sleek broken orbital ring framing the monogram
        ShapePath {
            strokeWidth: 16 * root.u
            strokeColor: root.accent
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: 160 * root.u
                centerY: 160 * root.u
                radiusX: 144 * root.u
                radiusY: 144 * root.u
                startAngle: -125
                sweepAngle: 235
            }
        }
        // Complementary faint closing arc completing the "O" silhouette
        ShapePath {
            strokeWidth: 8 * root.u
            strokeColor: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.30)
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: 160 * root.u
                centerY: 160 * root.u
                radiusX: 144 * root.u
                radiusY: 144 * root.u
                startAngle: 122
                sweepAngle: 100
            }
        }

        // Diagonal accent leg of the "R" (drawn under the stem/bowl for crisp seams)
        ShapePath {
            strokeWidth: -1
            fillColor: root.accent
            PathPolyline {
                path: [
                    Qt.point(106 * root.u, 162 * root.u),
                    Qt.point(150 * root.u, 162 * root.u),
                    Qt.point(204 * root.u, 248 * root.u),
                    Qt.point(158 * root.u, 248 * root.u)
                ]
            }
        }

        // Left vertical pillar of the "R"
        Rectangle {
            x: 64 * root.u
            y: 74 * root.u
            width: 40 * root.u
            height: 174 * root.u
            radius: 10 * root.u
            color: root.ink
        }

        // Curved upper bowl of the "R" (outer loop minus inner counter)
        ShapePath {
            strokeWidth: -1
            fillColor: root.ink
            fillRule: ShapePath.OddEvenFill

            startX: 94 * root.u
            startY: 74 * root.u
            PathLine { x: 144 * root.u; y: 74 * root.u }
            PathCubic {
                x: 144 * root.u; y: 178 * root.u
                control1X: 204 * root.u; control1Y: 74 * root.u
                control2X: 204 * root.u; control2Y: 178 * root.u
            }
            PathLine { x: 94 * root.u; y: 178 * root.u }
            PathLine { x: 94 * root.u; y: 74 * root.u }

            // Inner cutout
            PathMove { x: 104 * root.u; y: 108 * root.u }
            PathLine { x: 138 * root.u; y: 108 * root.u }
            PathCubic {
                x: 138 * root.u; y: 144 * root.u
                control1X: 162 * root.u; control1Y: 108 * root.u
                control2X: 162 * root.u; control2Y: 144 * root.u
            }
            PathLine { x: 104 * root.u; y: 144 * root.u }
            PathLine { x: 104 * root.u; y: 108 * root.u }
        }

        // Stem of the "i"
        Rectangle {
            x: 214 * root.u
            y: 136 * root.u
            width: 38 * root.u
            height: 112 * root.u
            radius: 12 * root.u
            color: root.ink
        }

        // Floating jewel dot of the "i" (echoing the "O" orbital accent)
        ShapePath {
            strokeWidth: -1
            fillColor: root.accent
            PathAngleArc {
                centerX: 233 * root.u
                centerY: 96 * root.u
                radiusX: 21 * root.u
                radiusY: 21 * root.u
                startAngle: 0
                sweepAngle: 360
            }
        }
    }
}
