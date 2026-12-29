function illyafetch --description "fastfetch com sprite e frase aleatórios da Illya"
    set -l src "$HOME/Docs/Media/Illyasviel von Einzbern"
    set -l cache "$HOME/.cache/illyafetch"
    set -l cfg "$HOME/.config/fastfetch"
    # caixa máxima em pixels: só reduz, sempre mantendo a proporção
    set -l box 300x420
    # altura da pixel art, em linhas (illyafetch --imagem mostra o sprite original)
    set -l linhas 26
    test $LINES -lt 30; and set linhas 20

    set -l pixel 1
    if set -l i (contains -i -- --imagem $argv)
        set pixel 0
        set -e argv[$i]
    end

    # gera/atualiza o cache de sprites redimensionados (+ tabela de tamanhos)
    set -l changed 0
    for f in $src/*"(中).png"
        set -l out $cache/(path basename $f)
        if not test -e $out; or test $f -nt $out
            mkdir -p $cache
            magick $f -resize "$box>" $out
            set changed 1
        end
    end
    if test $changed = 1; or not test -e $cache/sizes.tsv
        magick identify -format '%f %w %h\n' $cache/*.png >$cache/sizes.tsv
    end

    # contagem de updates: atualiza em segundo plano se tiver mais de 1h
    set -l upd $cache/updates
    if not test -e $upd; or test (math (date +%s) - (path mtime $upd)) -gt 3600
        touch $upd
        command nohup $cfg/illya-updates.sh >/dev/null 2>&1 &
        disown 2>/dev/null
    end

    # saudação por horário
    set -l h (date +%-H)
    set -l hi
    if test $h -ge 5 -a $h -lt 12
        set hi "おはよう、お兄ちゃん。"
    else if test $h -ge 12 -a $h -lt 18
        set hi "こんにちは、お兄ちゃん。"
    else if test $h -ge 18
        set hi "こんばんは、お兄ちゃん。"
    else
        set hi "まだ起きてるの、お兄ちゃん？"
    end

    # sorteia o sprite (todos com a mesma chance)
    set -l sprites $cache/*.png
    # a pixel art não usa os sprites 道場 (roupa de ginástica)
    test $pixel = 1; and set sprites (string match -v -- '*道場*' $sprites)
    set -l sprite (random choice $sprites)
    set -l name (path basename $sprite)

    # quanto espaço sobra pro texto: largura do terminal - (padding 2 + imagem + padding 3)
    set -l logo --logo $sprite # fallback: imagem do jeito antigo
    set -l avail (math $COLUMNS - 5)
    if test "$TERM" = xterm-kitty
        # tamanho da célula em pixels, pra converter o tamanho da imagem em colunas/linhas
        set -l win (kitten icat --print-window-size 2>/dev/null | string match -v 0x0 | string split x)

        set -l cols
        set -l rows

        # pixel art: converte cada sprite na primeira vez em cada tamanho, depois lê do cache
        if test $pixel = 1; and test (count $win) = 2
            # as informações ocupam até 50 colunas: a arte encolhe pra elas não quebrarem de linha
            set -l maxcols (math "min(60, $COLUMNS - 5 - 50)")
            set -l cw (math -s0 "$win[1] / $COLUMNS")
            set -l ch (math -s0 "$win[2] / $LINES")
            set -l art $cache/pixel/$linhas-$maxcols-{$cw}x$ch/$name
            if test $maxcols -lt 16
                set logo --logo none # janela estreita demais
                set avail $COLUMNS
            else
                if not test -e $art.txt; or test $src/$name -nt $art.txt; or test $cfg/illya-pixel.py -nt $art.txt
                    python3 $cfg/illya-pixel.py $src/$name $linhas $maxcols $cw $ch $art
                end
                set -l size (string split ' ' <$art.txt 2>/dev/null)
                if test (count $size) = 2
                    set sprite $art
                    set cols $size[1]
                    set rows $size[2]
                else
                    set pixel 0 # conversão falhou: usa a imagem original
                end
            end
        end

        # imagem original
        if test $pixel = 0; and test (count $win) = 2
            set -l wh (awk -v n=$name '$1 == n { print $2; print $3 }' $cache/sizes.tsv)
            if test (count $wh) = 2
                set cols (math -s0 "ceil($wh[1] / ($win[1] / $COLUMNS))")
                set rows (math -s0 "ceil($wh[2] / ($win[2] / $LINES))")
            end
        end

        if test -n "$rows"; and test $rows -le 30 # tabela de diacríticos tem 30 linhas
            set avail (math $COLUMNS - 5 - $cols)

            # imagem via "unicode placeholders" do kitty: ela fica presa ao texto,
            # então programas que limpam as imagens do terminal (ex.: superfile) não apagam ela
            set -l id (random 1 16777215)
            printf '\e_Ga=T,U=1,q=2,f=100,t=f,i=%d,c=%d,r=%d;%s\e\\' $id $cols $rows (printf %s $sprite | base64 -w0)
            set -l color (printf '\e[38;2;%d;%d;%dm' (math -s0 "bitand(floor($id / 65536), 255)") (math -s0 "bitand(floor($id / 256), 255)") (math -s0 "bitand($id, 255)"))
            set -l diac ̅ ̍ ̎ ̐ ̒ ̽ ̾ ̿ ͆ ͊ ͋ ͌ ͐ ͑ ͒ ͗ ͛ ͣ ͤ ͥ ͦ ͧ ͨ ͩ ͪ ͫ ͬ ͭ ͮ ͯ
            set -l raw $cache/logo.txt
            set -l rest (string repeat -n (math $cols - 1) \U0010EEEE)
            for r in (seq $rows)
                printf '%s\U0010EEEE%s̅%s\e[39m\n' $color $diac[$r] $rest
            end >$raw
            set logo --logo-type file-raw --logo $raw --logo-width $cols --logo-height $rows
        end
    end

    # frase do mesmo humor do sprite, que caiba na largura disponível
    set -l mood (awk -F'\t' -v n=$name '$2 == n { print $1 }' $cfg/illya-moods.txt)
    set -l quotes (string match -rv '^\s*(#|$)' <$cfg/illya-quotes.txt)
    set -l same (string match -- "$mood|*" $quotes)
    test -n "$same"; and set quotes $same # sprite sem humor: qualquer frase
    set -l fit
    for l in $quotes
        set -l p (string split -m2 '|' -- $l)
        test (math (string length -V -- $p[2]) + 7) -le $avail; and set -a fit $l
    end
    test -n "$fit"; and set quotes $fit
    set -l q (random choice $quotes | string split -m2 '|')

    # tradução: quebra em até 2 linhas se não couber
    set -l maxpt (math $avail - 5)
    set -l pt1 ""
    set -l pt2 ""
    for w in (string split ' ' -- $q[3])
        if test -z "$pt2"; and test (string length -V -- "$pt1 $w") -le $maxpt
            set pt1 (string trim -- "$pt1 $w")
        else
            set pt2 (string trim -- "$pt2 $w")
        end
    end

    ILLYA_HI=$hi ILLYA_JP=$q[2] ILLYA_PT=$pt1 ILLYA_PT2=$pt2 fastfetch $logo $argv
end
