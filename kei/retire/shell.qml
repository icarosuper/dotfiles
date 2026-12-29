// Animação de derrota da Kei antes de desligar. Quem chama é ~/.local/bin/kei-poweroff
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "kei-retire"
            color: "transparent"

            Rectangle { id: dim; anchors.fill: parent; color: "#0e070b"; opacity: 0 }
            AnimatedSprite {
                id: kei
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.7, 1350); height: width * 486 / 800
                source: Qt.resolvedUrl("sheet.png")
                frameWidth: 800; frameHeight: 486; frameCount: 58; frameRate: 30
                loops: 1; running: false; interpolate: false; opacity: 0
                finishBehavior: AnimatedSprite.FinishAtFinalFrame
            }
            Rectangle { id: black; anchors.fill: parent; color: "black"; opacity: 0 }

            SequentialAnimation {
                running: true
                ParallelAnimation {
                    NumberAnimation { target: dim; property: "opacity"; to: 0.85; duration: 350 }
                    NumberAnimation { target: kei; property: "opacity"; to: 1; duration: 250 }
                }
                ScriptAction { script: { kei.start(); if (win.modelData === Quickshell.screens[0]) Quickshell.execDetached(["mpv", "--no-terminal", "--no-video", "--no-config", "--volume=80", Quickshell.env("HOME") + "/.local/share/kei/voice/Battle_Retire.ogg"]); } }
                PauseAnimation { duration: 2300 }
                NumberAnimation { target: black; property: "opacity"; to: 1; duration: 700 }
                PauseAnimation { duration: 150 }
                ScriptAction { script: Qt.quit() }
            }
        }
    }
}
