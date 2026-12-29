// Workspaces como células de carga: atual acesa, ocupada cheia, vazia só com contorno.
// Ao trocar, a carga corre esticada até a nova célula, que pisca e solta um pulso.
import QtQuick
import QtQuick.Shapes
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root
    readonly property var list: (NiriService.allWorkspaces ?? []).filter(w => w.output === (root.parentScreen?.name ?? "")).sort((a, b) => a.idx - b.idx)

    component Cell: Shape {
        id: cs
        property color fill: "transparent"
        property color line: "transparent"
        property real lineWidth: 1.5
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: cs.fill
            strokeColor: cs.line
            strokeWidth: cs.lineWidth
            startX: 3
            startY: 8
            PathLine { x: cs.width - 3; y: 2 }
            PathLine { x: cs.width - 3; y: cs.height - 8 }
            PathLine { x: 3; y: cs.height - 2 }
            PathLine { x: 3; y: 8 }
        }
    }

    component Cells: Item {
        id: cells
        property bool vertical: true
        readonly property int cur: root.list.findIndex(w => w.is_active)
        readonly property real small: 19
        readonly property real big: 34
        implicitWidth: vertical ? 26 : grid.implicitWidth
        implicitHeight: vertical ? grid.implicitHeight : 26
        Grid {
            id: grid
            anchors.centerIn: parent
            columns: cells.vertical ? 1 : 99
            spacing: 2
            Repeater {
                model: root.list.length // só a quantidade: as células continuam vivas e animam
                Item {
                    id: cell
                    required property int index
                    readonly property var modelData: root.list[index] ?? ({})
                    readonly property bool on: modelData.is_active ?? false
                    readonly property bool busy: (modelData.active_window_id ?? null) !== null
                    property real len: on ? cells.big : cells.small
                    readonly property real cut: 6
                    width: cells.vertical ? 26 : len
                    height: cells.vertical ? len : 26
                    Behavior on len {
                        enabled: !Theme.motionOff
                        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                    }
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        opacity: ma.containsMouse || cell.on ? 1 : 0.9
                        ShapePath {
                            fillColor: cell.modelData.is_urgent ? "#f2c46d" : cell.busy ? "#7a2a50" : "transparent"
                            strokeColor: ma.containsMouse ? "#ff7ab8" : "#7a2a50"
                            strokeWidth: 1.5
                            startX: 3
                            startY: 2 + cell.cut
                            PathLine { x: cell.width - 3; y: 2 }
                            PathLine { x: cell.width - 3; y: cell.height - 2 - cell.cut }
                            PathLine { x: 3; y: cell.height - 2 }
                            PathLine { x: 3; y: 2 + cell.cut }
                        }
                    }
                    MouseArea {
                        id: ma
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NiriService.switchToWorkspace(cell.modelData.id)
                    }
                }
            }
        }
        Item {
            id: charge
            property bool ready: false
            property bool down: true
            property int last: -1
            // a ponta da frente chega antes da de trás, por isso a carga estica no caminho
            property real head: 0
            property real tail: cells.big
            property real flash: 0
            property real pulse: 1
            visible: cells.cur >= 0
            x: grid.x + (cells.vertical ? 0 : head)
            y: grid.y + (cells.vertical ? head : 0)
            width: cells.vertical ? 26 : Math.max(8, tail - head)
            height: cells.vertical ? Math.max(8, tail - head) : 26
            Behavior on head {
                enabled: charge.ready && !Theme.motionOff
                NumberAnimation { duration: charge.down ? 340 : 170; easing.type: charge.down ? Easing.InOutCubic : Easing.OutCubic }
            }
            Behavior on tail {
                enabled: charge.ready && !Theme.motionOff
                NumberAnimation { duration: charge.down ? 170 : 340; easing.type: charge.down ? Easing.OutCubic : Easing.InOutCubic }
            }
            function go(c) {
                if (c < 0 || c === last)
                    return;
                down = c > last;
                head = pos(c);
                tail = pos(c) + cells.big;
                if (last >= 0 && ready && !Theme.motionOff)
                    hit.restart();
                last = c;
            }
            function pos(c) {
                return c * (cells.small + grid.spacing);
            }
            Connections {
                target: cells
                function onCurChanged() {
                    charge.go(cells.cur);
                }
            }
            Component.onCompleted: {
                go(cells.cur);
                Qt.callLater(() => charge.ready = true);
            }
            SequentialAnimation {
                id: hit
                PropertyAction { target: charge; property: "pulse"; value: 1 }
                NumberAnimation { target: charge; property: "flash"; to: 0.55; duration: 90 }
                PauseAnimation { duration: 130 }
                NumberAnimation { target: charge; property: "flash"; to: 1; duration: 60 }
                ParallelAnimation {
                    NumberAnimation { target: charge; property: "flash"; to: 0; duration: 380; easing.type: Easing.OutQuad }
                    NumberAnimation { target: charge; property: "pulse"; from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic }
                }
            }
            Cell {
                readonly property real grow: 9 * charge.pulse
                anchors.fill: parent
                anchors.margins: -grow
                line: "#ff7ab8"
                lineWidth: 2
                opacity: 1 - charge.pulse
            }
            Cell {
                anchors.fill: parent
                fill: Qt.tint("#ff7ab8", Qt.rgba(1, 0.96, 0.98, 0.9 * charge.flash))
                line: "#ffc3df"
            }
        }
    }
    verticalBarPill: Component { Cells {} }
    horizontalBarPill: Component { Cells { vertical: false } }
}
