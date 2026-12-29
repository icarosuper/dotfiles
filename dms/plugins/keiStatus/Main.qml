// CPU e RAM juntas, desenhadas com o mesmo item do monitor padrão do DMS (SysmonBarItem). Clique: processos.
import QtQuick
import qs.Common
import qs.Services
import qs.Modules.DBar.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root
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
        value: ({
                icon: glyphName,
                main: true,
                level: v >= 90 ? 2 : v >= 75 ? 1 : 0,
                text: Math.round(v) + "%",
                vtext: Math.round(v) + "%",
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
            Stat { v: DgopService.memoryUsage; glyphName: "memory_alt" }
        }
    }
    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS
            Stat { v: DgopService.cpuUsage; glyphName: "memory" }
            Stat { v: DgopService.memoryUsage; glyphName: "memory_alt" }
        }
    }
}
