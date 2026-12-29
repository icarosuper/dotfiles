// Troca só o visual dos popups e da central (MomoTalk). Fila, gestos, botões e regras continuam sendo os do DMS.
// Se algo mudar numa atualização e o caminho abaixo falhar, aparece o popup original.
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root
    property int tries: 0
    property var patched: []

    Component {
        id: popup
        KeiPopup {}
    }

    // NotificationModal é filho direto do DMSShell, que guarda os gerenciadores (um por tela) num Variants
    function managers() {
        const shell = PopoutService.notificationModal?.parent;
        const out = [];
        for (const o of shell?.data ?? []) {
            for (const i of o?.instances ?? []) {
                if (i && i.popupComponent !== undefined && i.popupWindows !== undefined)
                    out.push(i);
            }
        }
        return out;
    }
    function install() {
        const list = managers();
        for (const m of list)
            m.popupComponent = popup;
        patched = list;
        if (list.length === 0 && tries++ < 20)
            retry.start();
        else if (list.length === 0)
            console.warn("keiNotifications: gerenciador de popups não encontrado; fica o visual do DMS");
    }
    Timer {
        id: retry
        interval: 500
        onTriggered: root.install()
    }
    Component.onCompleted: {
        Qt.callLater(install);
        Qt.callLater(center);
    }

    Component {
        id: momo
        KeiCenter {
            host: PopoutService.notificationCenterPopout
        }
    }
    function center() {
        const p = PopoutService.notificationCenterPopout;
        if (p && p.content !== momo)
            p.content = momo;
    }
    Connections {
        target: PopoutService
        function onNotificationCenterPopoutChanged() {
            root.center();
        }
    }
    Component.onDestruction: {
        for (const m of patched)
            if (m)
                m.popupComponent = null;
    }
    // telas ligadas depois ganham um gerenciador novo
    Connections {
        target: Quickshell
        function onScreensChanged() {
            root.tries = 0;
            retry.start();
        }
    }
}
