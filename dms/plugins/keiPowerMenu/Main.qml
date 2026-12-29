// Troca só o desenho do menu de energia. Teclas (P, S, L, R, X, D), segurar para confirmar e
// execução continuam sendo as do DMS (PowerMenuContent). Desligar o plugin devolve o menu original.
import QtQuick
import qs.Common
import qs.Services
import qs.Modals
import qs.Modules.Plugins

PluginComponent {
    id: root
    property var original: null

    QtObject {
        id: fakeLoader
        property bool active: true
        property var item: menu
    }

    // executa pelo menu original, para passar pelo mesmo caminho do DMS (lock, trocar usuário, ação própria)
    function real() {
        if (original)
            original.active = true;
        return original?.item ?? null;
    }

    PowerMenuModal {
        id: menu
        backgroundColor: "#170c13"
        borderColor: "#ff7ab8"
        borderWidth: 2
        cornerRadius: 0
        content: Component {
            KeiMenu {
                anchors.fill: parent
                onPowerActionRequested: action => menu.powerActionRequested(action, "", "")
                onLockRequested: menu.lockRequested()
                onSwitchUserRequested: menu.switchUserRequested()
                onCloseRequested: menu.close()
            }
        }
        // sempre no centro: é largo demais para abrir em cima da central de controle
        function openFromControlCenter(bounds, targetScreen) {
            openCentered();
        }
        onPowerActionRequested: (action, title, message) => {
            const m = root.real();
            if (m)
                m.powerActionRequested(action, title, message);
            else
                SessionService.executePowerAction(action);
        }
        onLockRequested: root.real()?.lockRequested()
        onSwitchUserRequested: root.real()?.switchUserRequested()
    }

    function install() {
        const cur = PopoutService.powerMenuModalLoader;
        if (cur && cur !== fakeLoader)
            original = cur;
        PopoutService.powerMenuModalLoader = fakeLoader;
        if (PopoutService.controlCenterPopout)
            PopoutService.controlCenterPopout.powerMenuModalLoader = fakeLoader;
    }
    Component.onCompleted: Qt.callLater(install)
    Component.onDestruction: {
        if (original)
            PopoutService.powerMenuModalLoader = original;
    }
    Connections {
        target: PopoutService
        // na partida o DMS registra o menu dele depois deste plugin
        function onPowerMenuModalLoaderChanged() {
            if (PopoutService.powerMenuModalLoader !== fakeLoader)
                Qt.callLater(root.install);
        }
        function onControlCenterPopoutChanged() {
            Qt.callLater(root.install);
        }
    }
}
