#!/bin/bash
# Compila o cosmic-files da versão instalada com a barra lateral fechada ao abrir. Uso: bash build.sh (precisa de git e cargo)
set -euo pipefail
O="$HOME/.local/share/kei/cosmic-files"; mkdir -p "$O"; V="epoch-$(pacman -Q cosmic-files | awk '{print $2}' | sed 's/^[0-9]*://;s/-.*//')"
S="${1:-$(mktemp -d)}"; echo "versão $V em $S"
[ -d "$S/src" ] || git clone -q --depth 1 -b "$V" https://github.com/pop-os/cosmic-files "$S"
cd "$S"
python3 - <<'P'
p='src/app.rs';s=open(p).read()
a='''            Mode::App => {
                core.window.show_context = flags.config.show_details;
'''
if 'kei: barra' not in s:
    assert s.count(a)==1,'o código mudou, conferir à mão'
    open(p,'w').write(s.replace(a,a+'                core.nav_bar_set_toggled(false); // kei: barra lateral fechada\n'))
P
nice -n 19 cargo build --release --locked --bin cosmic-files -j 10
install -m755 target/release/cosmic-files "$O/cosmic-files"; echo "$V" > "$O/versao"; echo PRONTO
