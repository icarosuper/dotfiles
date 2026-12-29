import QtQuick
import Quickshell
import qs.Common
import qs.Modules.DDash
import qs.Modules.Notifications
import qs.Services

// Central de notificações como MomoTalk. A lista, o histórico, os gestos e as teclas são os do DMS (NotificationsTab).
FocusScope {
    id: c
    required property var host
    readonly property alias tab: tab
    readonly property int pad: 18
    readonly property int head: 46
    readonly property real maxHeight: (host?.screen?.height ?? 1080) * NotificationMetrics.screenHeightRatio
    readonly property int count: NotificationService.notifications.length

    implicitHeight: Math.max(NotificationMetrics.centerMinHeight, Math.min(pad * 2 + head + Math.min(tab.contentHeight, NotificationMetrics.centerMaxHeight), maxHeight))

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            host.notificationHistoryVisible = false;
            event.accepted = true;
        } else if (event.key === Qt.Key_Left && tab.currentTab > 0) {
            tab.currentTab = 0;
            event.accepted = true;
        } else if (event.key === Qt.Key_Right && tab.currentTab === 0 && SettingsData.notificationHistoryEnabled) {
            tab.currentTab = 1;
            event.accepted = true;
        }
    }

    function find(o, test, out) {
        for (const k of o?.children ?? []) {
            if (test(k))
                out.push(k);
            else
                find(k, test, out);
        }
        return out;
    }
    Component {
        id: face
        KeiCardFace {}
    }
    function dress() {
        for (const card of find(tab, o => o.contentImageSource !== undefined && o.headerOnly !== undefined, [])) {
            if (card.children.some(k => k.objectName === "keiFace"))
                continue;
            const icon = card.children.find(k => k.width === NotificationMetrics.appIconSize && k.height === k.width);
            const text = card.children.find(k => k.spacing !== undefined);
            if (!icon || !text)
                continue;
            face.createObject(card, { card: card });
            card.surfaceColor = "#d9261520";
            card.radius = 0;
            for (const k of ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"])
                card[k] = 0;
            icon.visible = false;
            icon.anchors.leftMargin = 0;
            icon.width = 74;
            const title = find(text, o => o.text !== undefined && o.text !== "" && o.text === (card.notificationData?.summary ?? ""), [])[0];
            if (title) {
                title.font.family = "Jersey 10";
                title.font.pixelSize = 22;
            }
        }
        for (const b of find(tab, o => o.variant === "tonal" && o.buttonHeight !== undefined && o.text !== undefined, [])) {
            if (b.backgroundColor === undefined || b.objectName === "keiClear")
                continue;
            b.objectName = "keiClear";
            b.text = Qt.binding(() => tab.currentTab === 1 ? "Clear history" : "Clear all");
            b.backgroundColor = "#ff7ab8";
            b.textColor = "#2a0f1c";
            if (b.radius !== undefined)
                b.radius = 0;
        }
    }
    // cartões nascem quando chega aviso, ao abrir um grupo e ao rolar
    Timer {
        interval: 80
        repeat: true
        triggeredOnStart: true
        running: tab.live
        onTriggered: c.dress()
    }
    Component.onCompleted: {
        Qt.callLater(dress);
        // o fundo arredondado do DMS dá lugar ao painel cortado
        for (let o = c.parent, i = 0; o && i < 8; o = o.parent, i++)
            for (const k of o.children ?? [])
                if (k.targetRadius !== undefined && k.targetColor !== undefined)
                    k.visible = false;
    }

    KeiPanel {
        anchors.fill: parent
    }
    Text {
        x: c.pad + 2
        y: 14
        text: "MomoTalk"
        color: "#f4e6ec"
        font.family: "Jersey 10"
        font.pixelSize: 30
    }
    Text {
        anchors.right: parent.right
        anchors.rightMargin: c.pad + 8
        y: 19
        text: tab.currentTab === 1 ? "History" : c.count > 0 ? c.count + " new" : "Nothing new"
        color: "#f2c46d"
        font.family: "Jersey 10"
        font.pixelSize: 22
    }
    Item {
        anchors.fill: parent
        clip: true
        NotificationsTab {
            id: tab
            x: c.pad
            y: c.pad + c.head - 8
            width: parent.width - c.pad * 2
            height: Math.max(parent.height, c.host?.alignedHeight ?? 0) - c.pad * 2 - c.head + 8
            live: c.host?.shouldBeVisible ?? false
            sizeToContent: true
            settingsAction: true
            swipeBleed: c.pad - 2
            transientSurfaceTracker: c.host?.transientSurfaceTracker ?? null
            onSettingsRequested: c.host.requestSettings()
        }
    }
}
