import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.Notifications
import qs.Common
import qs.Modules.Notifications
import qs.Modules.Notifications.Popup
import "face.js" as Face

NotificationPopup {
    id: pop

    readonly property string face: Face.url(notificationData, critical, Quickshell.env("HOME"))
    readonly property bool critical: notificationData?.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Theme.error : Theme.primary
    property var card: null

    function find(o, test) {
        for (const c of o?.children ?? []) {
            if (test(c))
                return c;
            const r = find(c, test);
            if (r)
                return r;
        }
        return null;
    }

    Component.onCompleted: {
        const shadow = find(pop, o => o.targetRadius !== undefined && o.shadowEnabled !== undefined);
        const c = find(pop, o => o.contentImageSource !== undefined && o.headerOnly !== undefined);
        if (!shadow || !c)
            return;
        const host = shadow.parent;
        const kids = Array.from(host.children);
        const surface = kids.find(k => find(k, o => o === c));
        const icon = c.children.find(k => k.width === NotificationMetrics.appIconSize && k.height === k.width);
        const text = c.children.find(k => k.spacing !== undefined);
        if (!surface || !icon || !text)
            return;

        shadow.visible = false;
        for (const k of kids)
            if (k !== surface && k.z === 100)
                k.visible = false;
        surface.radius = 0;
        c.border.width = 0;

        // a coluna de texto é ancorada no ícone: a largura dele define onde ela começa
        icon.visible = false;
        icon.anchors.leftMargin = 0;
        icon.width = panel.side;
        const title = find(text, o => o.text !== undefined && o.text === (notificationData?.summary ?? "") && o.text !== "");
        if (title) {
            title.font.family = "Jersey 10";
            title.font.pixelSize = 23;
        }
        panel.parent = host;
        panel.anchors.fill = surface;
        panel.visible = true;
        card = c;
    }

    Item {
        id: panel
        readonly property int side: 100
        readonly property int cut: 16
        visible: false
        z: -1

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "#f2170c13"
                strokeColor: "transparent"
                PathPolyline { path: panel.outline(0) }
            }
        }
        Image {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 2
            anchors.rightMargin: panel.cut
            width: Math.min(sourceSize.width, parent.width - panel.side - panel.cut)
            height: parent.height - 4
            source: "assets/circuit.png"
            fillMode: Image.PreserveAspectCrop
            opacity: 0.12
        }
        Rectangle {
            width: panel.side
            height: parent.height
            color: Theme.withAlpha(pop.accent, 0.14)
        }
        Image {
            width: panel.side
            height: parent.height
            source: pop.face
            fillMode: Image.PreserveAspectCrop
            smooth: true
            mipmap: true
        }
        Rectangle {
            x: panel.side
            width: 2
            height: parent.height
            color: pop.accent
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: "transparent"
                strokeColor: pop.accent
                strokeWidth: 2
                joinStyle: ShapePath.MiterJoin
                PathPolyline { path: panel.outline(1) }
            }
        }
        function outline(m) {
            const w = width - m, h = height - m;
            return [Qt.point(m, m), Qt.point(w - cut, m), Qt.point(w, m + cut), Qt.point(w, h - cut), Qt.point(w - cut, h), Qt.point(m, h), Qt.point(m, m)];
        }
    }
}
