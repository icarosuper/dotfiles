function keifetch --description "fastfetch com sprite e frase aleatórios da Kei"
    set -l src $HOME/.local/share/kei/sprites
    set -l cache $HOME/.cache/keifetch
    set -l cfg $HOME/.config/fastfetch
    set -l linhas 22
    test "$LINES" -lt 28; and set linhas 18

    # contagem de updates (mesmo cache e script do illyafetch): atualiza em segundo plano a cada 1h
    set -l upd $HOME/.cache/illyafetch/updates
    if not test -e $upd; or test (math (date +%s) - (path mtime $upd)) -gt 3600
        mkdir -p (path dirname $upd); and touch $upd
        command nohup $cfg/illya-updates.sh >/dev/null 2>&1 &
        disown 2>/dev/null
    end

    set -l h (date +%-H)
    set -l hi "You're still up, Sensei?"
    if test $h -ge 5 -a $h -lt 12
        set hi "Good morning, Sensei."
    else if test $h -ge 12 -a $h -lt 18
        set hi "Good afternoon, Sensei."
    else if test $h -ge 18
        set hi "Good evening, Sensei."
    end
    switch (date +%m-%d)
        case 03-25
            set hi "What?! My birthday?"
        case 12-25
            set hi "It's not like I'm expecting a gift or anything."
        case 01-01
            set hi "Happy New Year, Sensei."
    end

    # humor -> sprite e frase combinando
    set -l humor (random choice calm shy angry happy)
    set -l nums (string match -r "^$humor .*" <$cfg/kei-moods.txt | string split ' ')[2..]
    set -l nome (random choice $nums)

    set -l logo --logo none
    set -l avail $COLUMNS
    if test "$TERM" = xterm-kitty
        set -l win (kitten icat --print-window-size 2>/dev/null | string match -v 0x0 | string split x)
        set -l maxcols (math "min(50, $COLUMNS - 5 - 46)")
        if test (count $win) = 2; and test $maxcols -ge 16
            set -l cw (math -s0 "$win[1] / $COLUMNS")
            set -l ch (math -s0 "$win[2] / $LINES")
            set -l art $cache/$linhas-$maxcols-{$cw}x$ch/$nome.png
            if not test -e $art.txt; or test $src/$nome.png -nt $art.txt
                python3 $cfg/illya-pixel.py $src/$nome.png $linhas $maxcols $cw $ch $art
            end
            set -l size (string split ' ' <$art.txt 2>/dev/null)
            if test (count $size) = 2
                set -l cols $size[1]
                set -l rows $size[2]
                set avail (math $COLUMNS - 5 - $cols)
                # "unicode placeholders" do kitty: a imagem fica presa ao texto
                set -l id (random 1 16777215)
                printf '\e_Ga=T,U=1,q=2,f=100,t=f,i=%d,c=%d,r=%d;%s\e\\' $id $cols $rows (printf %s $art | base64 -w0)
                set -l color (printf '\e[38;2;%d;%d;%dm' (math -s0 "bitand(floor($id / 65536), 255)") (math -s0 "bitand(floor($id / 256), 255)") (math -s0 "bitand($id, 255)"))
                set -l diac ̅ ̍ ̎ ̐ ̒ ̽ ̾ ̿ ͆ ͊ ͋ ͌ ͐ ͑ ͒ ͗ ͛ ͣ ͤ ͥ ͦ ͧ ͨ ͩ ͪ ͫ ͬ ͭ ͮ ͯ
                set -l raw $cache/logo-$fish_pid.txt
                set -l rest (string repeat -n (math $cols - 1) \U0010EEEE)
                for r in (seq $rows)
                    printf '%s\U0010EEEE%s̅%s\e[39m\n' $color $diac[$r] $rest
                end >$raw
                set logo --logo-type file-raw --logo $raw --logo-width $cols --logo-height $rows
            end
        end
    end

    # frase do mesmo humor, quebrada em até 2 linhas
    set -l q (random choice (string match -r "^$humor\|.*" <$cfg/kei-quotes.txt) | string split -m1 '|')[2]
    set -l max (math $avail - 6)
    set -l q1 ""
    set -l q2 ""
    for w in (string split ' ' -- "\"$q\"")
        if test -z "$q2"; and test (string length -V -- "$q1 $w") -le $max
            set q1 (string trim -- "$q1 $w")
        else
            set q2 (string trim -- "$q2 $w")
        end
    end

    KEI_HI=$hi KEI_Q1=$q1 KEI_Q2=$q2 fastfetch -c $cfg/kei.jsonc $logo $argv
    rm -f $cache/logo-$fish_pid.txt
end
