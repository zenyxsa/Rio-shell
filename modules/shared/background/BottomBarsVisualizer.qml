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

    readonly property bool wanted: Boolean(root.organic?.enable ?? false)
        && String(Config.options?.iris?.surround?.music ?? "widget") === "widget"
        && (root.isBarsMode || root.isLedMode)
        && Number(root.organic?.opacity ?? 0) === 0
        && Array.from(root.organic?.edges ?? []).includes("bottom")
        && !(Appearance._gameModeActive ?? false)
        && !(GlobalStates.screenLocked ?? false)
        && !root.windowObscured

    visible: root.wanted
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "rio:bottom-bars"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    anchors {
        left: true
        right: true
        bottom: true
    }
    implicitHeight: 220

    readonly property int groupCount: root.isLedMode ? 24 : 32
    readonly property int barCount: root.groupCount * 2
    readonly property int ledSegments: 12
    readonly property int dockClearHalf: 280
    readonly property int sidePad: 24
    readonly property int barGap: root.isLedMode ? 6 : 4
    readonly property int groupAvailableW: Math.max(100, Math.floor(root.width / 2 - root.dockClearHalf - root.sidePad))
    readonly property int barW: Math.max(5, Math.floor((root.groupAvailableW - (root.groupCount - 1) * root.barGap) / root.groupCount))
    readonly property int groupW: root.groupCount * root.barW + (root.groupCount - 1) * root.barGap
    readonly property int stripH: Math.max(40, root.height - 20)

    CavaProcess {
        id: cava
        active: root.wanted && root.visible
    }

    function levelAt(index: int): real {
        const pts = cava.points ?? []
        if (pts.length === 0) return 0
        const ceiling = Math.max(1, cava.normalizationCeiling ?? 1)
        const src = Math.floor(index * pts.length / Math.max(1, root.barCount))
        const raw = Math.min(1, (pts[Math.min(pts.length - 1, Math.max(0, src))] ?? 0) / ceiling)
        return Math.min(1, Math.pow(raw, 0.72) * 1.45)
    }

    // Separate Components loaded exclusively via Loader so switching between
    // "Bottom Bars" and "LED Blocks" cleanly tears down the previous mode
    // before constructing the new one — preventing delegate teardown races,
    // mid-flight animation overlap, and stale Row layout offsets.
    Component {
        id: barsModeComponent

        Item {
            id: barsScene
            anchors.fill: parent

            readonly property int count: 32
            readonly property int gap: 4
            readonly property int availW: Math.max(100, Math.floor(barsScene.width / 2 - root.dockClearHalf - root.sidePad))
            readonly property int colW: Math.max(5, Math.floor((barsScene.availW - (barsScene.count - 1) * barsScene.gap) / barsScene.count))
            readonly property int grpW: barsScene.count * barsScene.colW + (barsScene.count - 1) * barsScene.gap
            readonly property int grpH: Math.max(40, barsScene.height - 20)

            Item {
                id: leftBars
                width: barsScene.grpW
                height: barsScene.grpH
                x: Math.floor(barsScene.width / 2) - root.dockClearHalf - barsScene.grpW
                y: barsScene.height - 16 - barsScene.grpH

                Repeater {
                    model: barsScene.count
                    Item {
                        id: leftBarSlot
                        required property int index
                        readonly property real lvl: root.levelAt(index)
                        x: index * (barsScene.colW + barsScene.gap)
                        y: 0
                        width: barsScene.colW
                        height: leftBars.height

                        Rectangle {
                            width: leftBarSlot.width
                            height: Math.max(3, Math.round(leftBarSlot.lvl * leftBarSlot.height))
                            y: leftBarSlot.height - height
                            radius: Math.floor(width / 2)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: FamilyStyle.secondaryAccent }
                                GradientStop { position: 1.0; color: FamilyStyle.accent }
                            }
                            opacity: leftBarSlot.lvl > 0.03 ? (0.45 + 0.55 * leftBarSlot.lvl) : 0.16
                            Behavior on height { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }

            Item {
                id: rightBars
                width: barsScene.grpW
                height: barsScene.grpH
                x: Math.ceil(barsScene.width / 2) + root.dockClearHalf
                y: barsScene.height - 16 - barsScene.grpH

                Repeater {
                    model: barsScene.count
                    Item {
                        id: rightBarSlot
                        required property int index
                        readonly property real lvl: root.levelAt(barsScene.count - 1 - index)
                        x: index * (barsScene.colW + barsScene.gap)
                        y: 0
                        width: barsScene.colW
                        height: rightBars.height

                        Rectangle {
                            width: rightBarSlot.width
                            height: Math.max(3, Math.round(rightBarSlot.lvl * rightBarSlot.height))
                            y: rightBarSlot.height - height
                            radius: Math.floor(width / 2)
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: FamilyStyle.secondaryAccent }
                                GradientStop { position: 1.0; color: FamilyStyle.accent }
                            }
                            opacity: rightBarSlot.lvl > 0.03 ? (0.45 + 0.55 * rightBarSlot.lvl) : 0.16
                            Behavior on height { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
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

            readonly property int count: 24
            readonly property int gap: 6
            readonly property int segGap: 5
            readonly property int availW: Math.max(100, Math.floor(ledScene.width / 2 - root.dockClearHalf - root.sidePad))
            readonly property int colW: Math.max(5, Math.floor((ledScene.availW - (ledScene.count - 1) * ledScene.gap) / ledScene.count))
            readonly property int grpW: ledScene.count * ledScene.colW + (ledScene.count - 1) * ledScene.gap
            readonly property int grpH: Math.max(40, ledScene.height - 20)
            readonly property int segH: Math.max(4, Math.floor((ledScene.grpH - (root.ledSegments - 1) * ledScene.segGap) / root.ledSegments))

            Item {
                id: leftLeds
                width: ledScene.grpW
                height: ledScene.grpH
                x: Math.floor(ledScene.width / 2) - root.dockClearHalf - ledScene.grpW
                y: ledScene.height - 16 - ledScene.grpH

                Repeater {
                    model: ledScene.count
                    Item {
                        id: leftLedCol
                        required property int index
                        readonly property real lvl: root.levelAt(index)
                        x: index * (ledScene.colW + ledScene.gap)
                        y: 0
                        width: ledScene.colW
                        height: leftLeds.height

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
                                opacity: lit ? (0.68 + 0.32 * ratio) : 0.09
                                Behavior on opacity { NumberAnimation { duration: 65 } }
                            }
                        }
                    }
                }
            }

            Item {
                id: rightLeds
                width: ledScene.grpW
                height: ledScene.grpH
                x: Math.ceil(ledScene.width / 2) + root.dockClearHalf
                y: ledScene.height - 16 - ledScene.grpH

                Repeater {
                    model: ledScene.count
                    Item {
                        id: rightLedCol
                        required property int index
                        readonly property real lvl: root.levelAt(ledScene.count - 1 - index)
                        x: index * (ledScene.colW + ledScene.gap)
                        y: 0
                        width: ledScene.colW
                        height: rightLeds.height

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
                                opacity: lit ? (0.68 + 0.32 * ratio) : 0.09
                                Behavior on opacity { NumberAnimation { duration: 65 } }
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
