#!/bin/bash
# Monta o tema de ícones Kei-Folders: as pastas rosa do Papirus (GPL-3.0) sobre os ícones do COSMIC.
# Baixa o pacote do Arch, confere a assinatura e extrai só as pastas. Uso: icones.sh [destino]
set -euo pipefail
O="${1:-$HOME/.local/share/icons/Kei-Folders}"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
U="$(pacman -Sp papirus-icon-theme | tail -1)"
if [[ "$U" == file://* ]]; then cp "${U#file://}" "$T/p"; cp "${U#file://}.sig" "$T/p.sig"
else curl -fsSL -o "$T/p" "$U"; curl -fsSL -o "$T/p.sig" "$U.sig"; fi
gpg --homedir /etc/pacman.d/gnupg --no-permission-warning --lock-never --verify "$T/p.sig" "$T/p" 2>/dev/null || { echo "assinatura inválida"; exit 1; }
mkdir "$T/x"; bsdtar -xf "$T/p" -C "$T/x" --include 'usr/share/icons/Papirus/*/places/*'
python3 -I - "$T/x/usr/share/icons/Papirus" "$O" <<'P'
import os,shutil,sys
src,out=sys.argv[1:];sizes={22:(16,23),24:(24,31),32:(32,47),48:(48,63),64:(64,512)}
i='[Icon Theme]\nName=Kei Folders\nComment=Papirus pink folders (GPL-3.0) over the COSMIC icons\nInherits=Cosmic,Pop,Adwaita,hicolor\nDirectories='+','.join(f'{s}x{s}/places' for s in sizes)+'\n'
for s,(lo,hi) in sizes.items():
    d=f'{src}/{s}x{s}/places';o=f'{out}/{s}x{s}/places';os.makedirs(o,exist_ok=True)
    for f in os.listdir(d):
        for k in('folder','user'):
            if f.startswith(k+'-pink'):shutil.copyfile(os.path.realpath(f'{d}/{f}'),f"{o}/{f.replace(k+'-pink',k,1)}")
    i+=f'\n[{s}x{s}/places]\nSize={s}\nMinSize={lo}\nMaxSize={hi}\nType=Scalable\nContext=Places\n'
open(out+'/index.theme','w').write(i)
P
echo "pastas rosa em $O"
