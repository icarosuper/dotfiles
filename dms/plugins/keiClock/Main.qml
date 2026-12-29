// Relógio em fonte pixel. Clique abre o painel do DMS, como o relógio original.
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root
    pillClickAction: (x, y, w, section, screen) => PopoutService.toggleDankDash(0, x, y, w, section, screen)
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    component T: Text {
        property string f: "HH"
        text: Qt.formatDateTime(clock.date, f)
        color: "#f4e6ec"
        font.family: "Jersey 10"
        font.pixelSize: 29
        horizontalAlignment: Text.AlignHCenter
    }
    verticalBarPill: Component {
        Column {
            spacing: -8
            T { anchors.horizontalCenter: parent.horizontalCenter }
            T { f: "mm"; color: "#ff7ab8"; anchors.horizontalCenter: parent.horizontalCenter }
            Item { width: 1; height: 14 }
            T { f: "dd"; font.pixelSize: 19; color: "#cbb0bd"; anchors.horizontalCenter: parent.horizontalCenter }
            T { f: "MM"; font.pixelSize: 19; color: "#cbb0bd"; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
    horizontalBarPill: Component {
        Row {
            spacing: 8
            T { f: "HH:mm" }
            T { f: "dd/MM"; color: "#ff7ab8" }
        }
    }
}
