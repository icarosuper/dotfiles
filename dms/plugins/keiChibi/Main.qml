// Kei na barra e updates pendentes. Clique: updates. Botão direito: processos.
// Parada = normal; andando = atualizando pacotes; mexendo no tablet = CPU acima de 80%; reclamando = comando falhou;
// comemorando = download terminou; dançando = tem algo tocando; cochilando = 5 min sem mexer no PC.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Common
import qs.Services
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root
    property string shellMood: "idle"
    readonly property real cpu: DgopService.cpuUsage
    property bool hot: false
    // Fica no meio do vão entre os workspaces e o relógio (só na barra vertical, como último item da seção de cima).
    readonly property var bar: {
        let o = root.parent;
        while (o && o.vCenterSection === undefined)
            o = o.parent;
        return o ?? null;
    }
    readonly property real gapShift: {
        const l = bar?.vLeftSection, c = bar?.vCenterSection;
        if (!isVertical || !isLast || section !== "left" || !l || !c || !(c.contentSize > 0))
            return 0;
        const free = c.y + c.contentStart - (l.y + l.height);
        return Math.max(0, Math.round((free - (bar.sectionGap ?? 0)) / 2));
    }
    transform: Translate {
        y: root.gapShift
        Behavior on y {
            enabled: !Theme.motionOff
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }
    readonly property bool playing: MprisController.activePlayer?.isPlaying ?? false
    readonly property string mood: ["panic", "party", "dance", "sleep", "hang"].includes(shellMood) ? shellMood : (SystemUpdateService.isUpgrading || shellMood === "walk") ? "walk" : hot ? "hang" : playing ? "dance" : away.isIdle ? "sleep" : "idle"
    IdleMonitor {
        id: away
        timeout: 300
        respectInhibitors: true
    }
    // [quadros, largura do quadro, colunas, linhas]; cada quadro tem 192 px de altura
    readonly property var sheet: ({ idle: [60, 102, 40, 2], walk: [10, 137, 10, 1], hang: [51, 113, 36, 2], panic: [46, 118, 34, 2], sleep: [98, 129, 31, 4], dance: [66, 140, 29, 3], party: [51, 149, 27, 2] })
    // o serviço do DMS só conta depois da primeira checagem dele; até lá vale a contagem do fastfetch
    property int cached: 0
    readonly property int updates: SystemUpdateService.lastCheckUnix > 0 && !SystemUpdateService.hasError ? SystemUpdateService.updateCount : cached

    onCpuChanged: hot = cpu > (hot ? 65 : 80)
    pillClickAction: (x, y, w, section, screen) => {
        if (PopoutService.systemUpdateLoader)
            PopoutService.systemUpdateLoader.active = true;
        Qt.callLater(() => PopoutService.toggleSystemUpdate(x, y, w, section, screen));
    }
    pillRightClickAction: (x, y, w, section, screen) => {
        if (PopoutService.processListPopoutLoader)
            PopoutService.processListPopoutLoader.active = true;
        Qt.callLater(() => PopoutService.toggleProcessList(x, y, w, section, screen));
    }
    Component.onCompleted: {
        DgopService.addRef(["cpu"]);
        SystemUpdateService.addRef([]);
    }
    Component.onDestruction: {
        DgopService.removeRef(["cpu"]);
        SystemUpdateService.removeRef([]);
    }

    // escrito pelo fish (conf.d/kei.fish): walk | panic | idle; "party" vem do ntfy-desktop
    FileView {
        id: state
        path: Quickshell.env("HOME") + "/.cache/keifetch/state"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            root.shellMood = text().trim() || "idle";
            back.interval = root.shellMood === "panic" ? 8000 : root.shellMood === "walk" ? 1800000 : 12000;
            back.restart();
        }
    }
    FileView {
        path: Quickshell.env("HOME") + "/.cache/illyafetch/updates"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.cached = parseInt(text()) || 0
    }
    Timer {
        id: back
        onTriggered: root.shellMood = "idle"
    }

    component Kei: Item {
        id: k
        property int f: 0
        readonly property var s: root.sheet[root.mood]
        // a largura do quadro inclui o balanço do cabelo; nas poses largas ele pode passar um pouco da pílula
        readonly property real sc: Math.min(height / 192, width * 1.4 / s[1])
        width: 52
        height: 104
        Item {
            width: Math.round(k.s[1] * k.sc)
            height: Math.round(192 * k.sc)
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: root.mood === "walk" ? -9 : 0 // corre inclinada para a borda da tela
            anchors.bottom: parent.bottom
            clip: true
            Image {
                source: Qt.resolvedUrl("assets/" + root.mood + ".png")
                width: k.s[2] * parent.width
                height: k.s[3] * parent.height
                x: -(k.f % k.s[2]) * parent.width
                y: -Math.floor((k.f % k.s[0]) / k.s[2]) * parent.height
                smooth: true
                mipmap: true
            }
        }
        Connections {
            target: root
            function onMoodChanged() {
                k.f = 0;
            }
        }
        Timer {
            interval: root.mood === "sleep" ? 100 : 67
            repeat: true
            running: root.surfaceLive && !Theme.motionOff
            onTriggered: k.f = (k.f + 1) % k.s[0]
        }
    }
    component Upd: Row {
        visible: root.updates > 0
        spacing: 1
        DIcon {
            name: "deployed_code_update"
            size: 13
            color: "#f2c46d"
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: root.updates
            color: "#f2c46d"
            font.family: "Jersey 10"
            font.pixelSize: 18
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    verticalBarPill: Component {
        Column {
            spacing: 2
            Kei { anchors.horizontalCenter: parent.horizontalCenter }
            Upd { anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
    horizontalBarPill: Component {
        Row {
            spacing: 6
            Kei { width: 28; height: 30 }
            Upd { anchors.verticalCenter: parent.verticalCenter }
        }
    }
}
