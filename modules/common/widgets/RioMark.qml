import QtQuick
import QtQuick.Shapes

// The Rio Shell mark: a bold geometric "R" monogram by ZenyxSA.
// Vertical stem and curved bowl in `ink`, diagonal folded leg in `accent`,
// adapting automatically to the active light or dark theme.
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

        // Diagonal accent leg of the "R" (drawn first so stem/bowl edges sit cleanly above)
        ShapePath {
            strokeWidth: -1
            fillColor: root.accent
            PathPolyline {
                path: [
                    Qt.point(108 * root.u, 178 * root.u),
                    Qt.point(194 * root.u, 178 * root.u),
                    Qt.point(302 * root.u, 320 * root.u),
                    Qt.point(212 * root.u, 320 * root.u)
                ]
            }
        }

        // Left vertical pillar of the "R"
        ShapePath {
            strokeWidth: -1
            fillColor: root.ink
            PathPolyline {
                path: [
                    Qt.point(22 * root.u, 0),
                    Qt.point(100 * root.u, 0),
                    Qt.point(100 * root.u, 320 * root.u),
                    Qt.point(22 * root.u, 320 * root.u)
                ]
            }
        }

        // Curved upper bowl of the "R" (outer loop minus inner counter via OddEvenFill)
        ShapePath {
            strokeWidth: -1
            fillColor: root.ink
            fillRule: ShapePath.OddEvenFill

            startX: 98 * root.u
            startY: 0
            PathLine { x: 186 * root.u; y: 0 }
            PathCubic {
                x: 186 * root.u; y: 196 * root.u
                control1X: 298 * root.u; control1Y: 0
                control2X: 298 * root.u; control2Y: 196 * root.u
            }
            PathLine { x: 98 * root.u; y: 196 * root.u }
            PathLine { x: 98 * root.u; y: 0 }

            // Inner bowl cutout
            PathMove { x: 100 * root.u; y: 66 * root.u }
            PathLine { x: 174 * root.u; y: 66 * root.u }
            PathCubic {
                x: 174 * root.u; y: 132 * root.u
                control1X: 214 * root.u; control1Y: 66 * root.u
                control2X: 214 * root.u; control2Y: 132 * root.u
            }
            PathLine { x: 100 * root.u; y: 132 * root.u }
            PathLine { x: 100 * root.u; y: 66 * root.u }
        }
    }
}
