#!/bin/bash
# conta updates pendentes (repo + AUR) e grava no cache; roda em segundo plano
c="$HOME/.cache/illyafetch"; mkdir -p "$c"
repo=$(checkupdates 2>/dev/null); rc=$?
[ $rc -eq 1 ] && exit 1   # erro (ex.: offline): mantém o valor anterior
aur=$(yay -Qua 2>/dev/null)
n=$(printf '%s\n%s\n' "$repo" "$aur" | grep -c .)
echo "$n" > "$c/updates.tmp" && mv "$c/updates.tmp" "$c/updates"
