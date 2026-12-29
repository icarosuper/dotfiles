import QtQuick
import QtQuick.Shapes

Item {
    id: panel
    property int cut: 16
    clip: true
    function outline(m) {
        const w = width - m, h = height - m;
        return [Qt.point(m, m), Qt.point(w - cut, m), Qt.point(w, m + cut), Qt.point(w, h - cut), Qt.point(w - cut, h), Qt.point(m, h), Qt.point(m, m)];
    }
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
        width: Math.min(420, parent.width - panel.cut)
        source: "assets/circuit.png"
        fillMode: Image.PreserveAspectFit
        verticalAlignment: Image.AlignTop
        opacity: 0.12
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "transparent"
            strokeColor: "#ff7ab8"
            strokeWidth: 2
            joinStyle: ShapePath.MiterJoin
            PathPolyline { path: panel.outline(1) }
        }
    }
}
