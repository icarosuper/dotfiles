// Veste o launcher do DMS por cima das instâncias dele: painel cortado, letra em pixel e seleção rosa.
// Busca, teclas, modos e plugins não mudam. Se uma atualização mudar a estrutura, volta a aparecer o visual do DMS.
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Modules.Plugins

PluginComponent {
    id: root
    readonly property var modal: PopoutService.dankLauncherV2Modal
    readonly property var bar: PopoutService.spotlightBarModal
    readonly property string ink: "#f4e6ec"
    readonly property string dark: "#2a0f1c"

    Component {
        id: panelC
        KeiPanel {
            objectName: "keiPanel"
        }
    }

    function find(o, test, out) {
        for (const k of o?.children ?? []) {
            if (test(k))
                out.push(k);
            find(k, test, out);
        }
        return out;
    }
    function square(o) {
        for (const k of ["radius", "topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"])
            if (o[k] !== undefined)
                o[k] = 0;
    }

    function dressShell(content) {
        let mc = content.parent;
        while (mc && mc.slideOffset === undefined)
            mc = mc.parent;
        if (!mc || mc.children.some(k => k.objectName === "keiPanel"))
            return;
        const shadow = mc.children.find(k => k.targetRadius !== undefined);
        const wrap = mc.children.find(k => k !== shadow && find(k, o => o === content, []).length);
        if (!shadow || !wrap)
            return;
        shadow.visible = false;
        for (const k of mc.children)
            if (k !== wrap && k.border !== undefined)
                k.border.width = 0;
        const slim = wrap.height < 100; // busca rápida (Alt+Espaço)
        const p = panelC.createObject(mc, { z: -0.5, cut: slim ? 10 : 16 });
        p.anchors.fill = wrap;
        // rodapé: fundo arredondado do DMS
        for (const o of find(content, o => o.radius === Theme.windowRadius && o.border !== undefined && o.anchors.topMargin === -Theme.windowRadius, []))
            o.visible = false;
        const f = content.searchField;
        if (f) {
            const old = f.placeholderText;
            f.font.family = "Jersey 10";
            f.font.pixelSize = 26;
            f.backgroundColor = "transparent";
            f.normalBorderColor = "transparent";
            f.focusedBorderColor = "transparent";
            f.leftIconColor = f.leftIconFocusedColor = "#ff7ab8";
            f.placeholderText = Qt.binding(() => content.controller?.searchMode === "dmenu" ? content.controller.dmenuPlaceholder : "Search, Sensei");
            if (!slim)
                line.createObject(f);
        }
    }
    Component {
        id: line
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 2
            color: "#ff7ab8"
        }
    }

    function dressRow(row) {
        const col = row.children.find(k => {
            const t = Array.from(k.children).filter(x => x.elide !== undefined && x.text !== undefined);
            return t.length === 2;
        });
        if (!col)
            return;
        const [name, sub] = Array.from(col.children).filter(x => x.elide !== undefined && x.text !== undefined);
        const rich = () => row.item?._hRich && (!row.isSelected || row.item.data?.markup);
        const fmt = () => !rich() ? Text.PlainText : row.item.data?.markup ? Text.RichText : Text.StyledText;
        row.objectName = "keiRow";
        row.surfaceColor = "transparent";
        name.font.family = "Jersey 10";
        name.font.pixelSize = 23;
        name.color = Qt.binding(() => row.isSelected ? root.dark : row.item?.type === "dmenu" && row.item?.data?.urgent ? Theme.error : root.ink);
        name.textFormat = Qt.binding(fmt);
        name.text = Qt.binding(() => (rich() ? row.item?._hName : null) ?? row.item?.name ?? "");
        sub.color = Qt.binding(() => row.isSelected ? "#4d1a33" : "#cbb0bd");
        if (sub.textFormat !== undefined) {
            const was = sub.text;
            sub.textFormat = Qt.binding(fmt);
            sub.text = Qt.binding(() => (rich() ? row.item?._hSub : null) ?? row.subtitleText);
        }
        for (const i of find(row, o => o.name !== undefined && o.size !== undefined && o.color !== undefined && o.filled !== undefined, []))
            i.color = Qt.binding(() => row.isSelected ? root.dark : "#ff7ab8");
    }

    function dress(content) {
        if (!content)
            return;
        dressShell(content);
        for (const v of find(content, o => o.highlightItem !== undefined && o.contentItem !== undefined, [])) {
            const h = v.highlightItem;
            if (h && h.ring !== undefined && h.objectName !== "keiHi") {
                h.objectName = "keiHi";
                square(h);
                h.color = Qt.binding(() => h.ring ? "#33ff7ab8" : "#ff7ab8");
            }
            for (const k of v.contentItem.children)
                if (k.z === -1 && k.border !== undefined && k.border.width > 0)
                    k.border.width = 0;
        }
        for (const r of find(content, o => o.flatIndex !== undefined && o.showDescription !== undefined && o.objectName !== "keiRow", []))
            dressRow(r);
    }
    // linhas nascem conforme a busca e a rolagem
    Timer {
        interval: 60
        repeat: true
        triggeredOnStart: true
        running: root.modal?.spotlightOpen ?? false
        onTriggered: root.dress(root.modal.spotlightContent)
    }
    Timer {
        interval: 60
        repeat: true
        triggeredOnStart: true
        running: root.bar?.spotlightOpen ?? false
        onTriggered: root.dress(root.bar.spotlightContent)
    }
}
