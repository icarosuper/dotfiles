#!/usr/bin/env bash
# Uso:
#   ./install.sh pacotes   programas (pacotes/repo.txt e pacotes/aur.txt)
#   ./install.sh niri   setup atual: niri + DankMaterialShell, kitty, fish, fastfetch da Illya
#   ./install.sh hypr   setup antigo (legado): Hyprland + waybar, fish, fastfetch da Illya
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
MODE="${1:-}"

msg() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }

# Symlinks (arquivo a arquivo, preserva configs não versionadas)
link() {
    local src="$1" dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" && ! -L "$dst" ]]; then
        mv "$dst" "$dst.bak.$(date +%s)"
        warn "backup: $dst.bak.*"
    fi
    ln -sfn "$src" "$dst"
    msg "link: $dst -> $src"
}

# Nomes de pacotes de um arquivo, sem comentários nem linhas vazias
lista() { sed 's/#.*//' "$1" | xargs; }

install_pacotes() {
    local repo aur
    read -ra repo <<<"$(lista "$REPO/pacotes/repo.txt")"
    read -ra aur <<<"$(lista "$REPO/pacotes/aur.txt")"
    msg "Pacotes dos repositórios"
    sudo pacman -Syu --needed "${repo[@]}"
    command -v yay >/dev/null || { warn "yay não encontrado: instale-o e rode de novo para os pacotes do AUR"; exit 1; }
    msg "Pacotes do AUR"
    yay -S --needed "${aur[@]}"
}

install_niri() {
    msg "Instalando pacotes do niri (requer sudo)"
    sudo pacman -S --needed --noconfirm niri kitty jq python-pillow
    command -v dms >/dev/null || warn "DMS não encontrado: instale o pacote dux-shell (ou rode ./install.sh pacotes) antes de usar os binds do niri"

    # niri: os arquivos de dms/ são (re)gerados pelo DankMaterialShell; com a pasta
    # linkada, o que o DMS escrever já cai no repo
    link "$REPO/niri/config.kdl" "$CONFIG/niri/config.kdl"
    link "$REPO/niri/dms" "$CONFIG/niri/dms"
    for f in "$REPO"/niri/kei-*.kdl; do
        link "$f" "$CONFIG/niri/$(basename "$f")"
    done
    # usado pelos binds Mod+Return / Mod+T
    link "$REPO/niri/scripts" "$CONFIG/niri/scripts"

    # DMS: copiado (não linkado), porque ele regrava o settings.json e guarda coisas da máquina
    mkdir -p "$CONFIG/dms"
    for f in settings.json plugins.lock.json; do
        if [[ -e "$CONFIG/dms/$f" ]] && ! cmp -s "$REPO/dms/$f" "$CONFIG/dms/$f"; then
            cp "$CONFIG/dms/$f" "$CONFIG/dms/$f.bak.$(date +%s)"
            warn "backup: $CONFIG/dms/$f.bak.*"
        fi
        cp "$REPO/dms/$f" "$CONFIG/dms/$f"
    done
    msg "DMS configurado. Para os plugins: dms plugins restore && systemctl --user restart dms"

    # apps que abrem com a sessão; o Proton VPN espera a bandeja do DMS existir
    for f in "$REPO"/autostart/*.desktop; do
        link "$f" "$CONFIG/autostart/$(basename "$f")"
    done
    for f in "$REPO"/systemd/*/*.conf; do
        link "$f" "$CONFIG/systemd/user/${f#"$REPO/systemd/"}"
    done
    systemctl --user daemon-reload || true

    # kitty (dank-*.conf também são gerados pelo DMS a partir do wallpaper)
    for f in kitty.conf dank-tabs.conf dank-theme.conf; do
        link "$REPO/kitty/$f" "$CONFIG/kitty/$f"
    done
}

install_kei() {
    # tema da Kei (ver kei/README.md); as imagens e vozes não são versionadas
    local f
    for f in "$REPO"/dms/plugins/kei*/*.*; do
        link "$f" "$CONFIG/dms/${f#"$REPO/dms/"}"
    done
    for f in "$REPO"/kei/bin/*; do
        link "$f" "$HOME/.local/bin/$(basename "$f")"
    done
    link "$REPO/kei/retire/shell.qml" "$HOME/.local/share/kei/retire/shell.qml"
    link "$REPO/kei/kei-theme.json" "$HOME/.local/share/kei/kei-theme.json"
    link "$REPO/kei/btop/kei.theme" "$CONFIG/btop/themes/kei.theme"
    # cores dos programas
    local P="$REPO/kei/programas"
    link "$P/micro/kei.micro" "$CONFIG/micro/colorschemes/kei.micro"
    link "$P/superfile/kei.toml" "$CONFIG/superfile/theme/kei.toml"
    link "$P/lazygit/config.yml" "$CONFIG/lazygit/config.yml"
    link "$P/cava/config" "$CONFIG/cava/config"
    link "$P/bat/config" "$CONFIG/bat/config"
    link "$P/bat/Kei.tmTheme" "$CONFIG/bat/themes/Kei.tmTheme"
    link "$P/mpv/mpv.conf" "$CONFIG/mpv/mpv.conf"
    link "$P/mpv/input.conf" "$CONFIG/mpv/input.conf"
    link "$P/mpv/osc.conf" "$CONFIG/mpv/script-opts/osc.conf"
    # qimgv: copiado, porque ele regrava o arquivo; não mexe em um que já exista
    if [[ -e "$CONFIG/qimgv/qimgv.conf" ]]; then warn "qimgv.conf já existe, mantido (o do repo só acrescenta o atalho Q)"
    else mkdir -p "$CONFIG/qimgv"; cp "$P/qimgv/qimgv.conf" "$CONFIG/qimgv/qimgv.conf"; fi
    link "$P/ytmusic/kei.css" "$HOME/.local/share/kei/ytmusic/kei.css"
    if command -v bat >/dev/null; then bat cache --build >/dev/null; fi
    python3 "$P/cosmic/tema.py" "$CONFIG/cosmic"
    bash "$P/cosmic/icones.sh" || warn "pastas rosa não instaladas: rode kei/programas/cosmic/icones.sh de novo"
    [[ -d "$HOME/.local/share/kei/sprites" ]] || warn "imagens da Kei não encontradas em ~/.local/share/kei (não são versionadas): ver kei/README.md"
}

install_hypr() {
    msg "Instalando pacotes do Hyprland (requer sudo)"
    sudo pacman -S --needed --noconfirm \
        hyprland waybar \
        meson ninja cmake pkgconf git

    # Corrigir dono de /var/cache/hyprpm (hyprpm grava lá)
    if [[ -d /var/cache/hyprpm && "$(stat -c %U /var/cache/hyprpm)" != "$USER" ]]; then
        msg "Ajustando dono de /var/cache/hyprpm para $USER"
        sudo chown -R "$USER:$USER" /var/cache/hyprpm
    fi

    # Plugin split-monitor-workspaces
    local PLUGIN_URL="https://github.com/zjeffer/split-monitor-workspaces"
    local PLUGIN_NAME="split-monitor-workspaces"

    if ! hyprpm list 2>/dev/null | grep -q "$PLUGIN_NAME"; then
        msg "Adicionando plugin $PLUGIN_NAME"
        hyprpm update -v || true
        hyprpm add "$PLUGIN_URL"
    fi

    msg "Habilitando plugin"
    hyprpm enable "$PLUGIN_NAME" || true

    # Fallback: hyprpm às vezes falha ao copiar .so entre filesystems
    local PLUGIN_DIR="/var/cache/hyprpm/$USER/$PLUGIN_NAME"
    local SO="$PLUGIN_DIR/$PLUGIN_NAME.so"
    local BUILD_SO="/run/user/$(id -u)/hyprpm/$USER/build/lib${PLUGIN_NAME}.so"
    if [[ ! -f "$SO" && -f "$BUILD_SO" ]]; then
        warn "hyprpm não instalou o .so; copiando manualmente"
        cp "$BUILD_SO" "$SO"
    fi

    # hypr
    for f in hyprland.conf hyprsunset.conf keybindings.conf windowrules.conf workspaces.conf; do
        [[ -f "$REPO/hypr/$f" ]] && link "$REPO/hypr/$f" "$CONFIG/hypr/$f"
    done
    [[ -d "$REPO/hypr/scripts" ]] && link "$REPO/hypr/scripts" "$CONFIG/hypr/scripts"

    # waybar
    [[ -f "$REPO/waybar/config.jsonc" ]] && link "$REPO/waybar/config.jsonc" "$CONFIG/waybar/config.jsonc"
    [[ -d "$REPO/waybar/layouts" ]] && link "$REPO/waybar/layouts" "$CONFIG/waybar/layouts"
}

install_fish() {
    # arquivo a arquivo: atalhos pessoais que não vão pro repo (ver CLAUDE.md)
    # continuam existindo só na máquina, sem serem apagados por um link da pasta inteira
    local f
    for f in "$REPO"/fish/functions/*.fish; do
        link "$f" "$CONFIG/fish/functions/$(basename "$f")"
    done
    for f in "$REPO"/fish/completions/*.fish; do
        link "$f" "$CONFIG/fish/completions/$(basename "$f")"
    done
    # abreviações: com o link, o que o abbrAdd/abbrRm gravar já cai no repo
    for f in "$REPO"/fish/conf.d/*.fish; do
        link "$f" "$CONFIG/fish/conf.d/$(basename "$f")"
    done
}

install_fastfetch() {
    # fastfetch da Illya (ver fastfetch/README.md)
    msg "Instalando dependências do illyafetch"
    sudo pacman -S --needed --noconfirm fastfetch imagemagick python-pillow pacman-contrib noto-fonts-cjk
    for f in config.jsonc illya-quotes.txt illya-moods.txt illya-updates.sh illya-pixel.py kei.jsonc kei-moods.txt kei-quotes.txt; do
        [[ -f "$REPO/fastfetch/$f" ]] && link "$REPO/fastfetch/$f" "$CONFIG/fastfetch/$f"
    done
    [[ -d "$REPO/fastfetch/ideias" ]] && link "$REPO/fastfetch/ideias" "$CONFIG/fastfetch/ideias"
    # o greeting precisa ficar no config.fish (o cachyos-config.fish define o dele lá)
    if [[ -f "$CONFIG/fish/config.fish" ]] && ! grep -qE 'illyafetch|keifetch' "$CONFIG/fish/config.fish"; then
        printf '\n# fastfetch da Illya (sprite + frase aleatórios)\nfunction fish_greeting\n    illyafetch\nend\n' >> "$CONFIG/fish/config.fish"
        msg "fish_greeting -> illyafetch adicionado ao config.fish"
    fi
    [[ -d "$HOME/Docs/Media/Illyasviel von Einzbern" ]] || warn "sprites da Illya não encontrados em ~/Docs/Media/Illyasviel von Einzbern (não são versionados)"
}

case "$MODE" in
    pacotes) install_pacotes; msg "Feito. Agora: ./install.sh niri"; exit 0 ;;
    niri) install_niri; install_kei ;;
    hypr) install_hypr ;;
    *)
        warn "escolha: ./install.sh pacotes  (programas), ./install.sh niri  (setup atual)  ou  ./install.sh hypr  (legado)"
        exit 1
        ;;
esac
install_fish
install_fastfetch

case "$MODE" in
    niri) msg "Feito. O niri recarrega a config sozinho; abra um kitty novo." ;;
    hypr) msg "Feito. Reinicie Hyprland (ou rode: hyprpm reload -n) e waybar." ;;
esac
