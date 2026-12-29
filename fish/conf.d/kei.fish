# A Kei reclama quando um comando dá errado. Controle: kei on|off|mute|unmute
status is-interactive; or exit

# comando demorado terminou com a janela fora de foco: a Kei avisa (plugin done do CachyOS)
set -g __done_notification_command 'if test $exit_status -eq 0; kei-notify -a fish proud "$title" "$message"; else; kei-notify -a fish angry "$title" "$message"; end'

# humor da Kei na barra do DMS (plugin keiStatus): anda enquanto atualiza, saca o canhão quando algo falha
function __kei_mood
    mkdir -p $HOME/.cache/keifetch; and echo $argv[1] >$HOME/.cache/keifetch/state
end
function __kei_busy --on-event fish_preexec
    if string match -qr '^\s*(up|update|updateAnd\w+|yay|(sudo )?pacman -S\w*)(\s|$)' -- "$argv[1]"
        set -g __kei_walking 1
        __kei_mood walk
    end
end

function __kei_complain --on-event fish_postexec
    set -l st $status
    if set -q __kei_walking
        set -e __kei_walking
        __kei_mood idle
    end
    test "$kei_complain" = 0; and return
    # 0 = ok; acima de 128 = interrompido por sinal (Ctrl+C, SIGPIPE...)
    test $st -eq 0 -o $st -gt 128; and return

    # último comando da linha, sem sudo e sem variáveis na frente
    set -l cmd (string split -n -r -m1 -- '|' (string split -n -r '&&' -- (string split -n ';' -- "$argv[1]")[-1])[-1])[-1]
    set -l w (string match -rv '^(sudo|env|command|time|\w+=.*)$' -- (string split -n ' ' -- (string trim -- "$cmd")))
    set -l prog (path basename -- "$w[1]")
    # nesses, sair com 1 é resposta ("não achei", "é diferente") e não erro
    if test $st -eq 1; and contains -- "$prog" grep egrep fgrep rg ug ugrep ag diff cmp test '[' false fzf pgrep which type command kei git-diff
        return
    end

    # no máximo uma reclamação a cada 15 s
    set -l now (date +%s)
    test (math $now - 0"$__kei_last") -lt 15; and return
    set -g __kei_last $now
    __kei_mood panic

    # frase|voz correspondente (vazio = só texto ou um gemido de dano)
    set -l pool "How pathetic.|Battle_Defense_1" \
        "Because this is all your fault!!|CommonSkill" \
        "Are you listening, Sensei? You need to be diligent!|EventMission_Login_1_2" \
        "Ugh, seriously!|Lobby_4_1" \
        "Why am I always mad?|Lobby_2_1" \
        "Did you even read the error message?|" \
        "...I'm not going to say anything." "Work hard, Sensei. But maybe think first."
    if test $st -eq 127
        set pool "That's not even a command, Sensei.|" "How pathetic.|Battle_Defense_1" \
            "Typing properly is also part of being diligent.|" "Don't call me if you have nothing to talk about!|EventMission_1_2"
    else if test $st -eq 126
        set pool "Don't you dare make me do something weird.|Formation_In_1" "You don't have permission for that. Obviously.|"
    else if string match -qr '\b(test|tests|jest|vitest|pytest|check|lint)\b' -- "$cmd"
        set pool "As the QA, I'm rejecting this build.|" "Because this is all your fault!!|CommonSkill" "It worked on your machine? How nice. Fix it.|"
    else if test "$prog" = git
        set pool "Please don't break the repository, Sensei.|" "Are you listening, Sensei? You need to be diligent!|EventMission_Login_1_2"
    end
    set -l p (string split '|' -- (random choice $pool))
    printf '\e[38;2;255;122;184mKei:\e[0m \e[3;38;2;242;196;109m"%s"\e[0m\n' $p[1]

    # voz: 1 em cada 3, com pelo menos 5 min entre elas (vale para todos os terminais)
    test "$kei_voice" = 0; and return
    test (random 1 3) -eq 1; or return
    set -l stamp $HOME/.cache/keifetch/voice
    if test -e $stamp; and test (math $now - (path mtime $stamp)) -lt 300
        return
    end
    mkdir -p (path dirname $stamp); and touch $stamp
    set -l v $p[2]
    test -n "$v"; or set v Battle_Damage_(random 1 3)
    set -l f $HOME/.local/share/kei/voice/$v.ogg
    if test -e $f
        command mpv --no-terminal --no-video --no-config --volume=70 $f >/dev/null 2>&1 &
        disown 2>/dev/null
    end
end
