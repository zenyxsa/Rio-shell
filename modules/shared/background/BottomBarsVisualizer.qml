pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// Real vertical equalizer bars ("Bars") and stacked LED segments ("LED") along
// the bottom edge, automatically skipping the center Dock zone, sitting behind
// apps, and pausing when a window is open on the focused workspace.
PanelWindow {
    id: root

    readonly property var organic: Config.options?.background?.edgeWidgets?.organic ?? ({})
    readonly property string shapeKey: String(root.organic?.shape ?? "")
    readonly property bool isBarsMode: root.shapeKey === "cells"
    readonly property bool isLedMode: root.shapeKey === "ribbon"
    readonly property bool windowObscured: {
        const wsId = String(NiriService.focusedWorkspaceId ?? "")
        if (!wsId) return false
        const wins = NiriService.windows ?? []
        for (let i = 0; i < wins.length; i++) {
            if (String(wins[i]?.workspace_id ?? "") === wsId) return true
        }
        return false
    }

    // Keep the Bottom-layer surface mounted immediately on boot/restart so switching
    // workspaces isn't required; only hide on lockscreen, game mode, or fullscreen.
    readonly property bool wanted: Boolean(root.organic?.enable ?? false)
        && String(Config.options?.iris?.surround?.music ?? "widget") === "widget"
        && (root.isBarsMode || root.isLedMode)
        && Number(root.organic?.opacity ?? 0) === 0
        && Array.from(root.organic?.edges ?? []).includes("bottom")
        && !(Appearance._gameModeActive ?? false)
        && !(GameMode.visualizersSuppressed ?? false)
        && !(GlobalStates.screenLocked ?? false)

    visible: root.wanted
    color: "transparent"
    exclusiveZone: 0
    // Ignore panel/chassis reservation zones so this overlay always spans the
    // full output width (0..screenWidth) and stays centered on the Dock.
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "rio:bottom-bars"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    anchors {
        left: true
        right: true
        bottom: true
    }
    implicitHeight: 232

    readonly property int ledSegments: 12
    readonly property int baseDockClearHalf: 230
    readonly property int sidePad: 38
    readonly property int bottomPad: 30

    // Dynamically probe IrisState.dockBody when the iris family plugin is loaded
    // so modules/shared/ keeps no hard import on a plugin module.
    property var _irisState: null
    Component.onCompleted: {
        try {
            const probe = Qt.createQmlObject(
                'import QtQuick; import qs.modules.iris.state; QtObject { readonly property var ref: IrisState }',
                root,
                "BottomBarsVisualizerDockProbe"
            )
            if (probe) root._irisState = probe.ref
        } catch (e) {
            // Fallback to baseDockClearHalf if iris state module is unavailable.
        }
    }

    // Track the live Dock half-width (+ welded shoulder & breathing gap) so
    // opening more apps cleanly clears the equalizer wings with zero overlap.
    readonly property int dockClearHalf: {
        const state = root._irisState
        if (!state) return root.baseDockClearHalf
        const name = root.screen?.name ?? ""
        const shapes = state.dockBody?.[name] ?? []
        for (let i = 0; i < shapes.length; i++) {
            const s = shapes[i]
            if (s && s.id === "dock" && Number(s.width) > 0) {
                const shoulder = Math.round(Math.max(0, Number(s.fuse ?? 0)) * 0.35) + 10
                return Math.max(120, Math.ceil(Number(s.width) / 2 + shoulder))
            }
        }
        return root.baseDockClearHalf
    }

    CavaProcess {
        id: cava
        active: root.wanted && root.visible && !root.windowObscured && !(GameMode.visualizersSuppressed ?? false)
        sampleCount: 64
    }

    function levelAt(index: int, count: int): real {
        const pts = cava.points ?? []
        if (pts.length === 0 || count <= 0) return 0
        const ceiling = Math.max(1, cava.normalizationCeiling ?? 1)
        const span = cava.mirrored ? Math.max(1, Math.floor(pts.length / 2)) : pts.length
        const t = (index + 0.5) / count
        const src = Math.min(span - 1, Math.max(0, Math.floor(t * span)))
        const raw = Math.min(1, (pts[src] ?? 0) / ceiling)
        return Math.min(1, Math.pow(raw, 0.68) * 1.55)
    }

    // Separate Components loaded exclusively via Loader so switching between
    // "Bottom Bars" and "LED Blocks" cleanly tears down the previous mode
    // before constructing the new one — zero teardown races or overlap.
    Component {
        id: barsModeComponent

        Item {
            id: barsScene
            anchors.fill: parent

            readonly property int count: 40
            readonly property int gap: 5
            readonly property int baseAvailW: Math.max(100, Math.floor(barsScene.width / 2 - root.baseDockClearHalf - root.sidePad))
            // Compute bar width from the original 33-column baseline fit so adding
            // one column or resizing the Dock never moves the outer edges.
            readonly property int colW: Math.max(5, Math.floor((barsScene.baseAvailW - 32 * barsScene.gap) / 33))
            readonly property int grpW: barsScene.count * barsScene.colW + (barsScene.count - 1) * barsScene.gap
            readonly property int grpH: Math.max(40, barsScene.height - root.bottomPad - 6)
            readonly property int centerX: Math.round(barsScene.width / 2)
            readonly property int leftMaxX: barsScene.centerX - root.dockClearHalf
            readonly property int rightMinX: barsScene.centerX + root.dockClearHalf

            Item {
                id: leftBars
                width: barsScene.grpW
                height: barsScene.grpH
                x: root.sidePad
                y: barsScene.height - root.bottomPad - barsScene.grpH

                Repeater {
                    model: barsScene.count
                    Item {
                        id: leftBarSlot
                        required property int index
                        readonly property real lvl: root.levelAt(index, barsScene.count)
                        readonly property bool clearOfDock: (leftBars.x + x + width) <= barsScene.leftMaxX
                        x: index * (barsScene.colW + barsScene.gap)
                        y: 0
                        width: barsScene.colW
                        height: leftBars.height
                        opacity: clearOfDock ? 1 : 0
                        visible: opacity > 0.01
                        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                        Rectangle {
                            width: leftBarSlot.width
                            height: Math.max(4, Math.round(leftBarSlot.lvl * leftBarSlot.height))
                            y: leftBarSlot.height - height
                            radius: Math.floor(width / 2)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: FamilyStyle.secondaryAccent }
                                GradientStop { position: 1.0; color: FamilyStyle.accent }
                            }
                            opacity: leftBarSlot.lvl > 0.03 ? (0.48 + 0.52 * leftBarSlot.lvl) : 0.22
                        }
                    }
                }
            }

            Item {
                id: rightBars
                width: barsScene.grpW
                height: barsScene.grpH
                x: barsScene.width - root.sidePad - barsScene.grpW
                y: barsScene.height - root.bottomPad - barsScene.grpH

                Repeater {
                    model: barsScene.count
                    Item {
                        id: rightBarSlot
                        required property int index
                        readonly property real lvl: root.levelAt(barsScene.count - 1 - index, barsScene.count)
                        readonly property bool clearOfDock: (rightBars.x + x) >= barsScene.rightMinX
                        x: index * (barsScene.colW + barsScene.gap)
                        y: 0
                        width: barsScene.colW
                        height: rightBars.height
                        opacity: clearOfDock ? 1 : 0
                        visible: opacity > 0.01
                        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                        Rectangle {
                            width: rightBarSlot.width
                            height: Math.max(4, Math.round(rightBarSlot.lvl * rightBarSlot.height))
                            y: rightBarSlot.height - height
                            radius: Math.floor(width / 2)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: FamilyStyle.secondaryAccent }
                                GradientStop { position: 1.0; color: FamilyStyle.accent }
                            }
                            opacity: rightBarSlot.lvl > 0.03 ? (0.48 + 0.52 * rightBarSlot.lvl) : 0.22
                        }
                    }
                }
            }
        }
    }

    Component {
        id: ledModeComponent

        Item {
            id: ledScene
            anchors.fill: parent

            readonly property int count: 34
            readonly property int gap: 6
            readonly property int segGap: 5
            readonly property int baseAvailW: Math.max(100, Math.floor(ledScene.width / 2 - root.baseDockClearHalf - root.sidePad))
            // Keep column width from the 26-column baseline fit so the extra columns
            // and live Dock clearance never move either outer edge.
            readonly property int colW: Math.max(5, Math.floor((ledScene.baseAvailW - 25 * ledScene.gap) / 26))
            readonly property int grpW: ledScene.count * ledScene.colW + (ledScene.count - 1) * ledScene.gap
            readonly property int grpH: Math.max(40, ledScene.height - root.bottomPad - 6)
            readonly property int segH: Math.max(4, Math.floor((ledScene.grpH - (root.ledSegments - 1) * ledScene.segGap) / root.ledSegments))
            readonly property int centerX: Math.round(ledScene.width / 2)
            readonly property int leftMaxX: ledScene.centerX - root.dockClearHalf
            readonly property int rightMinX: ledScene.centerX + root.dockClearHalf

            Item {
                id: leftLeds
                width: ledScene.grpW
                height: ledScene.grpH
                x: root.sidePad
                y: ledScene.height - root.bottomPad - ledScene.grpH

                Repeater {
                    model: ledScene.count
                    Item {
                        id: leftLedCol
                        required property int index
                        readonly property real lvl: root.levelAt(index, ledScene.count)
                        readonly property bool clearOfDock: (leftLeds.x + x + width) <= ledScene.leftMaxX
                        x: index * (ledScene.colW + ledScene.gap)
                        y: 0
                        width: ledScene.colW
                        height: leftLeds.height
                        opacity: clearOfDock ? 1 : 0
                        visible: opacity > 0.01
                        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                        Repeater {
                            model: root.ledSegments
                            Rectangle {
                                required property int index
                                readonly property real ratio: index / Math.max(1, root.ledSegments - 1)
                                readonly property bool lit: leftLedCol.lvl * root.ledSegments > index + 0.15
                                x: 0
                                width: leftLedCol.width
                                height: ledScene.segH
                                y: leftLedCol.height - (index + 1) * ledScene.segH - index * ledScene.segGap
                                radius: 3
                                color: ratio > 0.65 ? FamilyStyle.secondaryAccent : FamilyStyle.accent
                                opacity: lit ? (0.68 + 0.32 * ratio) : 0.12
                            }
                        }
                    }
                }
            }

            Item {
                id: rightLeds
                width: ledScene.grpW
                height: ledScene.grpH
                x: ledScene.width - root.sidePad - ledScene.grpW
                y: ledScene.height - root.bottomPad - ledScene.grpH

                Repeater {
                    model: ledScene.count
                    Item {
                        id: rightLedCol
                        required property int index
                        readonly property real lvl: root.levelAt(ledScene.count - 1 - index, ledScene.count)
                        readonly property bool clearOfDock: (rightLeds.x + x) >= ledScene.rightMinX
                        x: index * (ledScene.colW + ledScene.gap)
                        y: 0
                        width: ledScene.colW
                        height: rightLeds.height
                        opacity: clearOfDock ? 1 : 0
                        visible: opacity > 0.01
                        Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

                        Repeater {
                            model: root.ledSegments
                            Rectangle {
                                required property int index
                                readonly property real ratio: index / Math.max(1, root.ledSegments - 1)
                                readonly property bool lit: rightLedCol.lvl * root.ledSegments > index + 0.15
                                x: 0
                                width: rightLedCol.width
                                height: ledScene.segH
                                y: rightLedCol.height - (index + 1) * ledScene.segH - index * ledScene.segGap
                                radius: 3
                                color: ratio > 0.65 ? FamilyStyle.secondaryAccent : FamilyStyle.accent
                                opacity: lit ? (0.68 + 0.32 * ratio) : 0.12
                            }
                        }
                    }
                }
            }
        }
    }

    Loader {
        id: modeLoader
        anchors.fill: parent
        active: root.wanted && root.width > 0 && root.height > 0
        sourceComponent: root.isLedMode ? ledModeComponent : (root.isBarsMode ? barsModeComponent : null)
    }
}
