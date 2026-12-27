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

    readonly property int barCount: root.isLedMode ? 50 : 64
    readonly property int ledSegments: 12
    readonly property real dockClearHalf: 210
    readonly property real barGap: root.isLedMode ? 6 : 4
    readonly property real sidePad: 24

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
        property real barW: 12
        property real barH: 200
        width: col.barW
        height: col.barH

        // Smooth Bars mode
        Rectangle {
            visible: root.isBarsMode
            width: parent.width
            height: Math.max(3, col.lvl * parent.height)
            y: parent.height - height
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0.0; color: FamilyStyle.secondaryAccent }
                GradientStop { position: 1.0; color: FamilyStyle.accent }
            }
            opacity: col.lvl > 0.03 ? (0.45 + 0.55 * col.lvl) : 0.16
            Behavior on height { NumberAnimation { duration: 75; easing.type: Easing.OutCubic } }
        }

        // Stacked LED Blocks mode
        Column {
            visible: root.isLedMode
            anchors.fill: parent
            spacing: 4
            readonly property real segH: Math.max(4, (height - (root.ledSegments - 1) * spacing) / root.ledSegments)
            Repeater {
                model: root.isLedMode ? root.ledSegments : 0
                Rectangle {
                    required property int index
                    readonly property int rank: root.ledSegments - 1 - index
                    readonly property real ratio: rank / Math.max(1, root.ledSegments - 1)
                    readonly property bool lit: col.lvl * root.ledSegments > rank + 0.15
                    width: col.width
                    height: parent.segH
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
        height: root.height - 20
        spacing: root.barGap

        readonly property int count: Math.floor(root.barCount / 2)
        readonly property real availableW: Math.max(100, root.width / 2 - root.dockClearHalf - root.sidePad)
        readonly property real barW: Math.max(5, (availableW - (count - 1) * spacing) / count)

        Repeater {
            model: leftGroup.count
            EqColumn {
                required property int index
                barW: leftGroup.barW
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
        height: root.height - 20
        spacing: root.barGap

        readonly property int count: Math.floor(root.barCount / 2)
        readonly property real availableW: Math.max(100, root.width / 2 - root.dockClearHalf - root.sidePad)
        readonly property real barW: Math.max(5, (availableW - (count - 1) * spacing) / count)

        Repeater {
            model: rightGroup.count
            EqColumn {
                required property int index
                barW: rightGroup.barW
                barH: rightGroup.height
                lvl: root.levelAt(leftGroup.count - 1 - index)
            }
        }
    }
}
