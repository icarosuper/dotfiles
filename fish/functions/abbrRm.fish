function abbrRm --description 'Remove uma ou mais abreviações salvas'
    if test (count $argv) -eq 0
        echo "Uso: abbrRm <nome> [nome...]"
        return 1
    end

    set -l arquivo $__fish_config_dir/conf.d/abbrs.fish
    set -l status_final 0

    for nome in $argv
        if not abbr --query $nome
            echo "abbrRm: '$nome' não é uma abreviação" >&2
            set status_final 1
            continue
        end
        abbr --erase $nome
        if test -f $arquivo
            set -l resto (string match -v -r -- "^abbr --add \Q$nome\E -- " < $arquivo)
            string join -n \n -- $resto >$arquivo
        end
        echo "Abreviação '$nome' removida"
    end

    return $status_final
end
