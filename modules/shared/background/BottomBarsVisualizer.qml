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
// apps, and pausing when a window is maximized or fullscreen.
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

    readonly property int barCount: root.isLedMode ? 48 : 64
    readonly property int groupCount: Math.floor(root.barCount / 2)
    readonly property int ledSegments: 12
    readonly property int dockClearHalf: 260
    readonly property int barGap: root.isLedMode ? 6 : 4
    readonly property int sidePad: 24
    readonly property int groupAvailableW: Math.max(100, Math.floor(root.width / 2 - root.dockClearHalf - root.sidePad))
    readonly property int sharedBarW: Math.max(5, Math.floor((root.groupAvailableW - (root.groupCount - 1) * root.barGap) / root.groupCount))
    readonly property int sharedGroupW: root.groupCount * root.sharedBarW + (root.groupCount - 1) * root.barGap

    CavaProcess {
        id: cava
        active: root.wanted && root.visible
    }

    function levelAt(index: int): real {
        const pts = cava.points ?? []
        if (pts.length === 0) return 0
        const ceiling = Math.max(1, cava.normalizationCeiling ?? 1)
        const src = Math.floor(index * pts.length / root.barCount)
        const raw = Math.min(1, (pts[Math.min(pts.length - 1, src)] ?? 0) / ceiling)
        return Math.min(1, Math.pow(raw, 0.72) * 1.45)
    }

    component EqColumn: Item {
        id: col
        required property real lvl
        property int barW: 12
        property int barH: 200
        width: col.barW
        height: col.barH
        clip: true

        // Smooth Bars mode
        Rectangle {
            visible: root.isBarsMode && !root.isLedMode
            width: parent.width
            height: Math.max(3, Math.round(col.lvl * parent.height))
            y: parent.height - height
            radius: Math.floor(width / 2)
            gradient: Gradient {
                GradientStop { position: 0.0; color: FamilyStyle.secondaryAccent }
                GradientStop { position: 1.0; color: FamilyStyle.accent }
            }
            opacity: col.lvl > 0.03 ? (0.45 + 0.55 * col.lvl) : 0.16
            Behavior on height { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
        }

        // Stacked LED Blocks mode (strict integer pixel spacing, zero overlap)
        Item {
            visible: root.isLedMode && !root.isBarsMode
            anchors.fill: parent
            readonly property int segGap: 5
            readonly property int segH: Math.max(4, Math.floor((height - (root.ledSegments - 1) * segGap) / root.ledSegments))
            Repeater {
                model: root.isLedMode ? root.ledSegments : 0
                Rectangle {
                    required property int index
                    readonly property int rank: index
                    readonly property real ratio: rank / Math.max(1, root.ledSegments - 1)
                    readonly property bool lit: col.lvl * root.ledSegments > rank + 0.15
                    x: 0
                    width: col.width
                    height: parent.segH
                    y: parent.height - (rank + 1) * parent.segH - rank * parent.segGap
                    radius: 3
                    color: ratio > 0.65 ? FamilyStyle.secondaryAccent : FamilyStyle.accent
                    opacity: lit ? (0.68 + 0.32 * ratio) : 0.09
                    Behavior on opacity { NumberAnimation { duration: 65 } }
                }
            }
        }
    }

    Row {
        id: leftGroup
        anchors.left: parent.left
        anchors.leftMargin: root.sidePad
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: root.sharedGroupW
        height: root.height - 20
        spacing: root.barGap

        Repeater {
            model: root.wanted ? root.groupCount : 0
            EqColumn {
                required property int index
                barW: root.sharedBarW
                barH: leftGroup.height
                lvl: root.levelAt(index)
            }
        }
    }

    Row {
        id: rightGroup
        anchors.right: parent.right
        anchors.rightMargin: root.sidePad
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 16
        width: root.sharedGroupW
        height: root.height - 20
        spacing: root.barGap

        Repeater {
            model: root.wanted ? root.groupCount : 0
            EqColumn {
                required property int index
                barW: root.sharedBarW
                barH: rightGroup.height
                lvl: root.levelAt(root.groupCount - 1 - index)
            }
        }
    }
}
