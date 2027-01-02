// CPU e RAM juntas, desenhadas com o mesmo item do monitor padrão do DMS (SysmonBarItem). Clique: processos.
import QtQuick
import qs.Common
import qs.Services
import qs.Modules.DBar.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root
    // RAM usada em GB, só o número, com uma casa decimal. As cores de alerta continuam pela porcentagem.
    readonly property string ramGb: (DgopService.usedMemoryMB / 1024).toFixed(1).replace(".", ",")
    pillClickAction: (x, y, w, section, screen) => {
        if (PopoutService.processListPopoutLoader)
            PopoutService.processListPopoutLoader.active = true;
        Qt.callLater(() => PopoutService.toggleProcessList(x, y, w, section, screen));
    }
    Component.onCompleted: DgopService.addRef(["cpu", "memory"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory"])

    component Stat: SysmonBarItem {
        id: s
        property real v: 0
        property string glyphName: ""
        property string label: Math.round(v) + "%"
        value: ({
                icon: glyphName,
                main: true,
                level: v >= 90 ? 2 : v >= 75 ? 1 : 0,
                text: label,
                vtext: label,
                reserve: "100%"
            })
        vertical: root.isVertical
        thickness: root.widgetThickness
        iconSize: Theme.barIconSize(root.barThickness, undefined, root.barConfig?.maximizeWidgetIcons, root.barConfig?.iconScale)
        textSize: Theme.barTextSize(root.barThickness, root.barConfig?.fontScale, root.barConfig?.maximizeWidgetText)
    }
    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingS
            Stat { v: DgopService.cpuUsage; glyphName: "memory" }
            Stat { v: DgopService.memoryUsage; glyphName: "memory_alt"; label: root.ramGb }
        }
    }
    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS
            Stat { v: DgopService.cpuUsage; glyphName: "memory" }
            Stat { v: DgopService.memoryUsage; glyphName: "memory_alt"; label: root.ramGb }
        }
    }
}
