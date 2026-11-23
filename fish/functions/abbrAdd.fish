function abbrAdd --description 'Cria uma abreviação salva (expande enquanto você digita)'
    if test (count $argv) -lt 2
        echo "Uso: abbrAdd <nome> <expansão...>"
        echo "Ex.: abbrAdd gs git status"
        return 1
    end

    set -l nome $argv[1]
    set -l expansao (string join ' ' -- $argv[2..])
    set -l arquivo $__fish_config_dir/conf.d/abbrs.fish

    # substitui se já existir
    if test -f $arquivo
        set -l resto (string match -v -r -- "^abbr --add \Q$nome\E -- " < $arquivo)
        string join -n \n -- $resto >$arquivo
    end

    printf 'abbr --add %s -- %s\n' $nome (string escape -- $expansao) >>$arquivo
    abbr --add $nome -- $expansao
    echo "Abreviação '$nome' → '$expansao' criada"
end
