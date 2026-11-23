set -g pure_color_primary b478e6        # diretório: roxo do casaco
set -g pure_color_success dc465f        # ❯ : vermelho dos olhos
set -g pure_color_mute 8c8296           # git, host: cinza-lilás
set -g pure_color_git_branch e6a0c8     # branch: rosa
set -g pure_color_warning d9b66a        # duração do comando: dourado
function fish_greeting
    illyafetch
    echo
    for i in (seq 0 7); printf '\e[4%sm    ' $i; end; printf '\e[0m\n'
    for i in (seq 0 7); printf '\e[10%sm    ' $i; end; printf '\e[0m\n\n'
    printf '  digita uns comandos pra ver o prompt (ls, git status num repo...)\n'
end
