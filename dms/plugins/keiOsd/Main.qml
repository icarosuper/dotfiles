// Troca só o conteúdo dos indicadores de volume e brilho. Quando aparecer, por quanto tempo e em que
// posição continuam sendo decididos pelo DMS. Para voltar ao original: desligar o plugin e reiniciar o dms.
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root
    property int tries: 0

    Component {
        id: level
        KeiLevel {}
    }

    function install() {
        let n = 0;
        for (const o of PopoutService.notificationModal?.parent?.data ?? []) {
            for (const v of o?.item?.data ?? []) {
                for (const osd of v?.instances ?? []) {
                    if (osd?.osdKind !== "volume" && osd?.osdKind !== "brightness")
                        continue;
                    n++;
                    osd.osdWidth = 460;
                    osd.osdHeight = 212;
                    osd.surfaceRadius = 0;
                    osd.content = level;
                }
            }
        }
        if (n === 0 && tries++ < 20)
            retry.start();
        else if (n === 0)
            console.warn("keiOsd: indicadores não encontrados; fica o visual do DMS");
    }
    Timer {
        id: retry
        interval: 700
        onTriggered: root.install()
    }
    Component.onCompleted: Qt.callLater(install)
    Connections {
        target: Quickshell
        function onScreensChanged() {
            root.tries = 0;
            retry.start();
        }
    }
}
