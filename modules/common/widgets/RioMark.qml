import QtQuick
import QtQuick.Shapes

// The Rio Shell mark: a luxury 3-in-1 geometric "RiO" emblem by ZenyxSA.
// Features a soft gradient orbital "O" ring framing a refined "R" and "i"
// monogram on a subtle translucent glass plate, adapting to light/dark themes.
Item {
    id: root
    property real implicitSize: 48
    property color ink: "#f1efe9"
    property color accent: "#b89bff"
    implicitWidth: implicitSize
    implicitHeight: implicitSize

    readonly property real u: Math.min(width, height) / 320
    readonly property color accentSoft: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.22)
    readonly property color accentGlow: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.42)
    readonly property color inkDim: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.16)
    readonly property color inkMid: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.34)
    readonly property color accentBright: Qt.lighter(root.accent, 1.24)

    // Subtle soft ambient glow halo behind the emblem
    Rectangle {
        anchors.centerIn: parent
        width: 296 * root.u
        height: 296 * root.u
        radius: width / 2
        color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.10)
    }

    // Crafted inner glass disc giving the emblem depth & presence
    Rectangle {
        anchors.centerIn: parent
        width: 256 * root.u
        height: 256 * root.u
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.11) }
            GradientStop { position: 1.0; color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.05) }
        }
        border.width: Math.max(1, 2 * root.u)
        border.color: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.18)
    }

    Shape {
        width: 320 * root.u
        height: 320 * root.u
        anchors.centerIn: parent
        preferredRendererType: Shape.CurveRenderer

        // Outer "O" orbital halo track
        ShapePath {
            strokeWidth: 28 * root.u
            strokeColor: root.accentSoft
            fillColor: "transparent"
            PathAngleArc {
                centerX: 160 * root.u
                centerY: 160 * root.u
                radiusX: 138 * root.u
                radiusY: 138 * root.u
                startAngle: 0
                sweepAngle: 360
            }
        }

        // Bold primary luminous "O" arc with smooth round caps
        ShapePath {
            strokeWidth: 22 * root.u
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            strokeColor: root.accentBright
            PathAngleArc {
                centerX: 160 * root.u
                centerY: 160 * root.u
                radiusX: 138 * root.u
                radiusY: 138 * root.u
                startAngle: -135
                sweepAngle: 245
            }
        }

        // Bold secondary orbital dash completing the "O" symmetry
        ShapePath {
            strokeWidth: 14 * root.u
            strokeColor: root.inkMid
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: 160 * root.u
                centerY: 160 * root.u
                radiusX: 138 * root.u
                radiusY: 138 * root.u
                startAngle: 124
                sweepAngle: 88
            }
        }

        // Diagonal gradient ribbon leg of the "R"
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 112 * root.u; y1: 158 * root.u
                x2: 196 * root.u; y2: 238 * root.u
                GradientStop { position: 0.0; color: root.accentBright }
                GradientStop { position: 1.0; color: root.accent }
            }
            PathPolyline {
                path: [
                    Qt.point(114 * root.u, 158 * root.u),
                    Qt.point(152 * root.u, 158 * root.u),
                    Qt.point(200 * root.u, 236 * root.u),
                    Qt.point(158 * root.u, 236 * root.u)
                ]
            }
        }

        // Curved upper bowl of the "R" (outer loop minus inner counter)
        ShapePath {
            strokeWidth: -1
            fillColor: root.ink
            fillRule: ShapePath.OddEvenFill

            startX: 100 * root.u
            startY: 84 * root.u
            PathLine { x: 146 * root.u; y: 84 * root.u }
            PathCubic {
                x: 146 * root.u; y: 174 * root.u
                control1X: 198 * root.u; control1Y: 84 * root.u
                control2X: 198 * root.u; control2Y: 174 * root.u
            }
            PathLine { x: 100 * root.u; y: 174 * root.u }
            PathLine { x: 100 * root.u; y: 84 * root.u }

            PathMove { x: 108 * root.u; y: 114 * root.u }
            PathLine { x: 140 * root.u; y: 114 * root.u }
            PathCubic {
                x: 140 * root.u; y: 144 * root.u
                control1X: 162 * root.u; control1Y: 114 * root.u
                control2X: 162 * root.u; control2Y: 144 * root.u
            }
            PathLine { x: 108 * root.u; y: 144 * root.u }
            PathLine { x: 108 * root.u; y: 114 * root.u }
        }

        // Tiny glowing halo behind the "i" jewel dot
        ShapePath {
            strokeWidth: -1
            fillColor: root.accentGlow
            PathAngleArc {
                centerX: 224 * root.u
                centerY: 102 * root.u
                radiusX: 27 * root.u
                radiusY: 27 * root.u
                startAngle: 0
                sweepAngle: 360
            }
        }

        // Crisp jewel dot of the "i"
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: 218 * root.u; centerY: 96 * root.u
                focalX: 216 * root.u; focalY: 94 * root.u
                centerRadius: 24 * root.u
                focalRadius: 2 * root.u
                GradientStop { position: 0.0; color: Qt.lighter(root.accent, 1.45) }
                GradientStop { position: 1.0; color: root.accent }
            }
            PathAngleArc {
                centerX: 224 * root.u
                centerY: 102 * root.u
                radiusX: 18 * root.u
                radiusY: 18 * root.u
                startAngle: 0
                sweepAngle: 360
            }
        }
    }

    // Left vertical pillar of the "R"
    Rectangle {
        x: 74 * root.u
        y: 84 * root.u
        width: 34 * root.u
        height: 152 * root.u
        radius: 10 * root.u
        color: root.ink
    }

    // Rounded vertical stem of the "i"
    Rectangle {
        x: 208 * root.u
        y: 138 * root.u
        width: 32 * root.u
        height: 98 * root.u
        radius: 11 * root.u
        color: root.ink
    }

    // Tiny orbital satellite spark on the top-right edge of the "O" ring
    Rectangle {
        x: 246 * root.u
        y: 44 * root.u
        width: 14 * root.u
        height: 14 * root.u
        radius: width / 2
        color: root.ink
        opacity: 0.85
    }
}
