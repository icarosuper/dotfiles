// Arrastar no cano ajusta, clicar no núcleo amarelo silencia, botão direito abre a escolha da saída de som.
import QtQuick
import QtQuick.Shapes
import qs.Common

Item {
    id: k
    readonly property var osd: {
        let o = k.parent;
        while (o && !(o.host && o.host.osdKind !== undefined))
            o = o.parent;
        return o?.host ?? null;
    }
    readonly property bool volume: osd?.osdKind === "volume"
    readonly property bool muted: volume && (osd?.audio?.muted ?? false)
    readonly property int value: osd?.value ?? 0
    readonly property int maximum: osd?.maximum ?? 100

    Component.onCompleted: {
        // fundo e borda arredondados do DMS dão lugar ao painel cortado
        let c = k.parent;
        while (c && c.childHovered === undefined)
            c = c.parent;
        for (const i of c?.children ?? [])
            if (i.targetRadius !== undefined || (i.border !== undefined && i.z === 1))
                i.visible = false;
    }

    function outline(m) {
        const w = width - m, h = height - m, c = 16;
        return [Qt.point(m, m), Qt.point(w - c, m), Qt.point(w, m + c), Qt.point(w, h - c), Qt.point(w - c, h), Qt.point(m, h), Qt.point(m, m)];
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "#f2170c13"
            strokeColor: "#ff7ab8"
            strokeWidth: 2
            joinStyle: ShapePath.MiterJoin
            PathPolyline { path: k.outline(1) }
        }
    }
    Image {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 2
        anchors.rightMargin: 16
        width: 380
        height: parent.height - 4
        source: "assets/circuit.png"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.12
    }

    Item {
        x: 20
        y: 8
        width: parent.width - 44
        height: 58
        Item {
            id: hush
            property int f: 0
            visible: k.muted
            width: 33
            height: 60
            clip: true
            anchors.verticalCenter: parent.verticalCenter
            Image {
                source: "assets/mute.png"
                width: 38 * parent.width
                height: 2 * parent.height
                x: -(hush.f % 38) * parent.width
                y: -Math.floor(hush.f / 38) * parent.height
                mipmap: true
            }
            Timer {
                interval: 67
                repeat: true
                running: k.muted && (k.osd?.presented ?? false) && !Theme.motionOff
                onTriggered: hush.f = (hush.f + 1) % 52
            }
        }
        Text {
            x: k.muted ? 45 : 0
            anchors.verticalCenter: parent.verticalCenter
            text: k.muted ? "Muted. Shh." : k.volume ? "Volume" : "Brightness"
            color: "#f4e6ec"
            font.family: "Jersey 10"
            font.pixelSize: 28
        }
        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: k.muted ? "--" : k.value
            color: k.muted ? "#cbb0bd" : "#ff7ab8"
            font.family: "Jersey 10"
            font.pixelSize: 42
        }
    }
    Item {
        id: gun
        x: 20
        y: 70
        width: parent.width - 44
        height: width * 206 / 716
        Image {
            anchors.fill: parent
            source: "assets/gun.png"
            mipmap: true
            opacity: k.muted ? 0.4 : 1
        }
        Rectangle {
            x: parent.width * 0.374
            y: parent.height * 0.4
            width: parent.width * 0.052
            height: parent.height * 0.22
            radius: 5
            color: "#ffd34d"
            opacity: k.muted ? 0 : 0.75 * Math.min(1, k.value / 100)
        }
        Rectangle {
            id: barrel
            x: parent.width * 0.534
            y: parent.height * 0.415
            width: parent.width * 0.45
            height: parent.height * 0.2
            color: "#170c13"
            Row {
                anchors.fill: parent
                anchors.margins: 2
                spacing: 2
                Repeater {
                    model: 10
                    Rectangle {
                        required property int index
                        width: (barrel.width - 4 - 18) / 10
                        height: barrel.height - 4
                        color: k.muted || index >= Math.ceil(k.value / 10) ? "#3d2432" : index > 6 ? "#f2c46d" : "#ff7ab8"
                        Behavior on color {
                            ColorAnimation { duration: 120 }
                        }
                    }
                }
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        property bool dragging: false
        function level(x) {
            const p = (x - gun.x - barrel.x) / barrel.width;
            k.osd?.requestLevel(Math.round(Math.max(0, Math.min(1, p)) * Math.min(100, k.maximum)));
        }
        onContainsMouseChanged: k.osd?.setChildHovered(containsMouse)
        onPressed: e => {
            if (e.button === Qt.RightButton) {
                k.osd?.expand();
                return;
            }
            const x = e.x - gun.x, y = e.y - gun.y;
            dragging = y > 0 && x > barrel.x - 10;
            if (dragging)
                level(e.x);
            else if (y > 0 && x > gun.width * 0.3)
                k.osd?.iconClicked();
        }
        onPositionChanged: e => {
            if (dragging && pressed)
                level(e.x);
        }
        onReleased: dragging = false
        onWheel: e => k.osd?.requestLevel(Math.max(0, Math.min(k.maximum, k.value + (e.angleDelta.y > 0 ? 5 : -5))))
    }
}
