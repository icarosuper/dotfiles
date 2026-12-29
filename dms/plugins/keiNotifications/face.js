.pragma library
// kei-notify já manda a expressão pronta; nos outros apps ela sai do conteúdo do aviso
function url(data, critical, home) {
    const icon = String(data?.appIcon ?? "");
    if (icon.includes("/kei/notify/"))
        return icon.startsWith("file:") ? icon : "file://" + icon;
    return "file://" + home + "/.local/share/kei/notify/" + mood(data, critical) + ".png";
}
function mood(data, critical) {
    const app = String(data?.appName ?? "").toLowerCase();
    const text = (String(data?.summary ?? "") + " " + String(data?.body ?? "")).toLowerCase();
    if (/discord|vesktop|slack|telegram|whatsapp|signal|thunderbird|mail/.test(app))
        return "calm"; // mensagem de gente: o texto não diz nada sobre o PC
    if (critical || /fail|error|falh|erro\b|denied|crash|offline|disconnect|desconect/.test(text))
        return "worried";
    if (/battery|bateria|remind|lembrete|update|atualiza/.test(text))
        return "reminder";
    if (/finish|complete|success|captured|conclu|sucesso|pronto|saved|salv/.test(text))
        return "proud";
    return "calm";
}
