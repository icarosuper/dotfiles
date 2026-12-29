import QtQuick
import QtQuick.Shapes
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.PowerMenu

FocusScope {
    id: root
    signal powerActionRequested(string action)
    signal lockRequested
    signal switchUserRequested
    signal closeRequested

    readonly property var info: ({
            reboot: ["ex", "Reboot", "Insert disc again."],
            logout: ["staff", "Log out", "Return your badge."],
            poweroff: ["gun", "Power off", "Battle Retire"],
            lock: ["key", "Lock", "I'll keep watch."],
            suspend: ["disc", "Suspend", "A short rest."],
            hibernate: ["disc", "Hibernate", "A long rest."],
            restart: ["book", "Restart DMS", "Read it again."]
        })
    readonly property int count: Math.max(1, logic.visibleActions.length)
    readonly property real cardW: 158
    readonly property real gap: 12
    readonly property real desiredWidth: count * cardW + (count - 1) * gap + 52
    implicitHeight: 356

    function resetState() {
        logic.resetState();
    }
    function cancelHold() {
        logic.cancelHold();
    }
    function move(step) {
        logic.selectedIndex = (logic.selectedIndex + step + count) % count;
    }

    // Lógica e teclado originais do DMS; fica invisível atrás do desenho.
    PowerMenuContent {
        id: logic
        anchors.fill: parent
        focus: true
        opacity: 0
        onPowerActionRequested: action => root.powerActionRequested(action)
        onLockRequested: root.lockRequested()
        onSwitchUserRequested: root.switchUserRequested()
        onCloseRequested: root.closeRequested()
    }
    // o menu original é vertical e não usa as setas laterais; aqui os cartões ficam lado a lado
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
            move(event.key === Qt.Key_Right ? 1 : -1);
            event.accepted = true;
        }
    }

    Item {
        anchors.fill: parent
        clip: true
        MouseArea {
            anchors.fill: parent
        }
        Image {
            source: Qt.resolvedUrl("assets/circuit.png")
            width: 460
            height: 460
            x: parent.width - 380
            y: -190
            opacity: 0.16
        }
        Text {
            id: title
            x: 26
            y: 16
            text: "Leaving already, Sensei?"
            color: "#f4e6ec"
            font.family: "Jersey 10"
            font.pixelSize: 40
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 26
            anchors.baseline: title.baseline
            readonly property string cur: logic.getActionAtIndex(logic.selectedIndex)
            text: logic.committedAction !== "" ? "Release to confirm" : logic.showHoldHint ? "Hold longer to confirm" : logic.needsConfirmation && logic.actionNeedsConfirm(cur) ? "Hold to confirm" : "Activates immediately"
            color: logic.showHoldHint ? "#f2c46d" : "#cbb0bd"
            font.family: "Jersey 10"
            font.pixelSize: 22
        }
        Row {
            x: 26
            y: 82
            spacing: root.gap
            Repeater {
                model: logic.visibleActions
                Item {
                    id: card
                    required property int index
                    required property string modelData
                    readonly property var act: logic.getActionData(modelData) ?? ({})
                    readonly property var inf: root.info[modelData] ?? ["", act.label ?? modelData, ""]
                    readonly property bool sel: logic.selectedIndex === index
                    readonly property real hold: logic.committedAction === modelData ? 1 : logic.holdActionIndex === index ? logic.holdProgress : 0
                    readonly property color ink: sel ? "#3a0b22" : "#f4e6ec"
                    width: root.cardW
                    height: 248

                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            fillColor: card.sel ? "#ff7ab8" : "#241520"
                            strokeColor: card.sel ? "#ffc3df" : "#7a2a50"
                            strokeWidth: 2
                            startX: 1
                            startY: 1
                            PathLine { x: card.width - 19; y: 1 }
                            PathLine { x: card.width - 1; y: 19 }
                            PathLine { x: card.width - 1; y: card.height - 1 }
                            PathLine { x: 19; y: card.height - 1 }
                            PathLine { x: 1; y: card.height - 19 }
                            PathLine { x: 1; y: 1 }
                        }
                    }
                    // carga do canhão enquanto segura
                    Row {
                        x: 24
                        y: card.height - 14
                        spacing: 3
                        visible: card.hold > 0
                        Repeater {
                            model: 10
                            Rectangle {
                                required property int index
                                width: (card.width - 24 - 12 - 27) / 10
                                height: 6
                                color: card.hold * 10 > index ? "#3a0b22" : "#40ffffff"
                            }
                        }
                    }
                    Rectangle {
                        x: 10
                        y: 10
                        width: 26
                        height: 26
                        visible: (card.act.key ?? "") !== ""
                        color: card.sel ? "#3a0b22" : "#170c13"
                        border.width: 1
                        border.color: "#ff7ab8"
                        Text {
                            anchors.centerIn: parent
                            text: card.act.key ?? ""
                            color: "#ff7ab8"
                            font.family: "Jersey 10"
                            font.pixelSize: 22
                        }
                    }
                    Image {
                        visible: card.inf[0] !== ""
                        source: card.inf[0] ? Qt.resolvedUrl("assets/" + card.inf[0] + ".png") : ""
                        width: 118
                        height: 92
                        x: 20
                        y: 48
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }
                    DIcon {
                        visible: card.inf[0] === ""
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 66
                        name: card.act.icon ?? "terminal"
                        size: 56
                        color: card.ink
                    }
                    Text {
                        width: card.width - 12
                        x: 6
                        y: 160
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: card.inf[1]
                        color: card.ink
                        font.family: "Jersey 10"
                        font.pixelSize: 28
                    }
                    Text {
                        width: card.width - 12
                        x: 6
                        y: 194
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: card.inf[2]
                        color: card.sel ? "#5a1a38" : "#cbb0bd"
                        font.pixelSize: 14
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: {
                            logic.selectedIndex = card.index;
                            logic.startHold(card.modelData, card.index);
                        }
                        onReleased: logic.committedAction !== "" ? logic.executeCommittedAction() : logic.cancelHold()
                        onCanceled: logic.cancelHold()
                    }
                }
            }
        }
    }
}
