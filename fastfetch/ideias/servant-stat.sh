#!/bin/bash
# imprime "RANK  barra  detalhe" para cada parâmetro da ficha
rank_bar() { # $1 = nota 0-10
  local n=$1 r; r=(E E D D C C B B A A EX); local b=""
  for i in $(seq 1 10); do [ $i -le $n ] && b+="■" || b+="·"; done
  printf '%-2s  %s' "${r[$n]}" "$b"
}
case $1 in
  str) # 筋力: CPU livre (load médio de 1 min / núcleos)
    l=$(cut -d' ' -f1 /proc/loadavg); c=$(nproc)
    n=$(awk -v l=$l -v c=$c 'BEGIN{x=10-int(l/c*10+0.5); if(x<0)x=0; print x}')
    t=$(sensors 2>/dev/null | awk '/Tctl/{gsub(/[+°C]/,"",$2); print int($2); exit}')
    printf '%s  \033[38;2;150;140;160mcpu %s%% livre · %s°C' "$(rank_bar $n)" "$((n*10))" "${t:-?}";;
  end) # 耐久: uptime
    s=$(cut -d. -f1 /proc/uptime); h=$((s/3600))
    if   [ $h -ge 168 ]; then n=10; elif [ $h -ge 72 ]; then n=9; elif [ $h -ge 24 ]; then n=7
    elif [ $h -ge 6 ]; then n=5; elif [ $h -ge 1 ]; then n=3; else n=1; fi
    printf '%s  \033[38;2;150;140;160mligada há %dh%02dm' "$(rank_bar $n)" $h $(((s%3600)/60));;
  agi) # 敏捷: RAM livre
    read t a < <(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{print t,a}' /proc/meminfo)
    n=$((a*10/t)); printf '%s  \033[38;2;150;140;160mram %d / %d GiB livre' "$(rank_bar $n)" $((a/1048576)) $((t/1048576));;
  mag) # 魔力: disco livre
    read sz av < <(df -B1G --output=size,avail / | tail -1)
    n=$(( (av*10/sz)*2 )); [ $n -gt 10 ] && n=10
    printf '%s  \033[38;2;150;140;160mdisco %d GiB livre' "$(rank_bar $n)" $av;;
  luk) # 幸運: updates pendentes
    u=$(cat ~/.cache/illyafetch/updates 2>/dev/null || echo 0)
    if [ $u -eq 0 ]; then n=10; elif [ $u -le 10 ]; then n=8; elif [ $u -le 50 ]; then n=6
    elif [ $u -le 150 ]; then n=4; else n=1; fi
    printf '%s  \033[38;2;150;140;160m%s update(s) pendente(s)' "$(rank_bar $n)" $u;;
  np) # 宝具: GPU
    printf 'EX  \033[38;2;220;70;95m「RTX 3060 Ti」\033[38;2;150;140;160m · 8 GiB';;
esac
